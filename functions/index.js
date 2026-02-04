const functions = require('firebase-functions');
const admin = require('firebase-admin');
const AWS = require('aws-sdk');
const cors = require('cors')({ origin: true });
require('dotenv').config();

// Initialize Firebase Admin SDK
admin.initializeApp();

// Configure AWS SES
const ses = new AWS.SES({
  region: process.env.AWS_REGION || 'us-east-1',
  accessKeyId: process.env.AWS_ACCESS_KEY_ID,
  secretAccessKey: process.env.AWS_SECRET_ACCESS_KEY
});

/**
 * Send verification email via AWS SES
 */
exports.sendVerificationEmail = functions.https.onRequest((req, res) => {
  cors(req, res, async () => {
    try {
      // Validate request method
      if (req.method !== 'POST') {
        return res.status(405).json({ error: 'Method not allowed' });
      }

      // Extract parameters
      const { email, code, userId } = req.body;

      // Validate inputs
      if (!email || !code || !userId) {
        return res.status(400).json({ error: 'Missing required fields: email, code, userId' });
      }

      // Email validation regex
      const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
      if (!emailRegex.test(email)) {
        return res.status(400).json({ error: 'Invalid email format' });
      }

      // Validate verification code (4 digits)
      if (!/^\d{4}$/.test(code)) {
        return res.status(400).json({ error: 'Invalid verification code format' });
      }

      // Prepare email HTML template
      const htmlTemplate = `
        <!DOCTYPE html>
        <html lang="pt-BR">
        <head>
          <meta charset="UTF-8">
          <meta name="viewport" content="width=device-width, initial-scale=1.0">
          <style>
            body {
              font-family: 'Arial', sans-serif;
              background-color: #f5f5f5;
              margin: 0;
              padding: 20px;
            }
            .container {
              max-width: 600px;
              margin: 0 auto;
              background-color: white;
              border-radius: 8px;
              box-shadow: 0 2px 8px rgba(0,0,0,0.1);
              padding: 40px 30px;
            }
            .header {
              text-align: center;
              margin-bottom: 30px;
            }
            .logo {
              font-size: 32px;
              font-weight: bold;
              color: #FF6B35;
              margin-bottom: 10px;
            }
            .title {
              font-size: 24px;
              color: #333;
              margin: 20px 0;
              font-weight: bold;
            }
            .content {
              color: #666;
              font-size: 16px;
              line-height: 1.6;
              margin-bottom: 30px;
            }
            .code-container {
              background-color: #f0f0f0;
              border: 2px dashed #FF6B35;
              border-radius: 8px;
              padding: 20px;
              text-align: center;
              margin: 30px 0;
            }
            .verification-code {
              font-size: 48px;
              font-weight: bold;
              color: #FF6B35;
              letter-spacing: 10px;
              font-family: 'Courier New', monospace;
            }
            .code-note {
              font-size: 14px;
              color: #999;
              margin-top: 15px;
            }
            .footer {
              text-align: center;
              color: #999;
              font-size: 12px;
              margin-top: 30px;
              border-top: 1px solid #eee;
              padding-top: 20px;
            }
            .warning {
              background-color: #fff3cd;
              border-left: 4px solid #ffc107;
              padding: 15px;
              margin: 20px 0;
              border-radius: 4px;
              color: #856404;
              font-size: 14px;
            }
          </style>
        </head>
        <body>
          <div class="container">
            <div class="header">
              <div class="logo">🔝 No Topo</div>
              <p style="color: #999; margin: 0;">Verificação de Email</p>
            </div>

            <div class="title">Código de Verificação</div>

            <div class="content">
              <p>Olá!</p>
              <p>Você solicitou verificação de email para sua conta no <strong>No Topo</strong>.</p>
              <p>Use o código abaixo para confirmar seu email:</p>
            </div>

            <div class="code-container">
              <div class="verification-code">${code}</div>
              <div class="code-note">Válido por 10 minutos</div>
            </div>

            <div class="warning">
              <strong>⚠️ Segurança:</strong> Nunca compartilhe este código com ninguém. A equipe do No Topo nunca pedirá por este código por email, mensagem ou telefone.
            </div>

            <div class="content">
              <p>Se você não solicitou este código, ignorem este email. Sua conta está segura.</p>
            </div>

            <div class="footer">
              <p>© 2026 No Topo. Todos os direitos reservados.</p>
              <p>Este é um email automatizado. Não responda a este email.</p>
              <p>
                <a href="#" style="color: #FF6B35; text-decoration: none;">Política de Privacidade</a> | 
                <a href="#" style="color: #FF6B35; text-decoration: none;">Termos de Uso</a>
              </p>
            </div>
          </div>
        </body>
        </html>
      `;

      // Prepare plain text template
      const textTemplate = `
No Topo - Verificação de Email

Código de Verificação: ${code}

Use este código para confirmar seu email.
Válido por 10 minutos.

Segurança: Nunca compartilhe este código com ninguém.

© 2026 No Topo
      `.trim();

      // Email parameters for SES
      const params = {
        Source: process.env.AWS_SES_SENDER_EMAIL || 'brunodecastro2909@gmail.com',
        Destination: {
          ToAddresses: [email]
        },
        Message: {
          Subject: {
            Data: `No Topo - Seu código de verificação é: ${code}`,
            Charset: 'UTF-8'
          },
          Body: {
            Html: {
              Data: htmlTemplate,
              Charset: 'UTF-8'
            },
            Text: {
              Data: textTemplate,
              Charset: 'UTF-8'
            }
          }
        }
      };

      // Send email via AWS SES
      const result = await ses.sendEmail(params).promise();

      // Log email sending
      console.log(`✅ Email enviado para ${email} (MessageId: ${result.MessageId})`);

      // Update Firestore with email verification record
      try {
        const db = admin.firestore();
        await db.collection('email_verifications').add({
          userId,
          email,
          code,
          messageId: result.MessageId,
          sentAt: admin.firestore.FieldValue.serverTimestamp(),
          expiresAt: new Date(Date.now() + 10 * 60 * 1000), // 10 minutes
          verified: false
        });
      } catch (dbError) {
        console.error('Erro ao registrar no Firestore:', dbError);
        // Continue mesmo se Firestore falhar
      }

      // Success response
      return res.status(200).json({
        success: true,
        message: 'Email de verificação enviado com sucesso',
        email: email.replace(/(.{2})(.*)(@.*)/, '$1***$3'), // Mask email
        messageId: result.MessageId
      });

    } catch (error) {
      console.error('Erro ao enviar email:', error);

      // Specific error handling
      if (error.code === 'MessageRejected') {
        return res.status(400).json({
          error: 'Email rejeitado pelo servidor',
          details: error.message
        });
      }

      if (error.code === 'InvalidParameterValue') {
        return res.status(400).json({
          error: 'Email não verificado na AWS SES',
          details: error.message
        });
      }

      // Generic error response
      return res.status(500).json({
        error: 'Falha ao enviar email de verificação',
        details: process.env.NODE_ENV === 'development' ? error.message : undefined
      });
    }
  });
});

/**
 * Verify email code
 */
exports.verifyEmailCode = functions.https.onRequest((req, res) => {
  cors(req, res, async () => {
    try {
      if (req.method !== 'POST') {
        return res.status(405).json({ error: 'Method not allowed' });
      }

      const { userId, email, code } = req.body;

      if (!userId || !email || !code) {
        return res.status(400).json({ error: 'Missing required fields' });
      }

      const db = admin.firestore();
      const snapshot = await db.collection('email_verifications')
        .where('userId', '==', userId)
        .where('email', '==', email)
        .where('code', '==', code)
        .where('verified', '==', false)
        .limit(1)
        .get();

      if (snapshot.empty) {
        return res.status(400).json({ error: 'Código inválido ou expirado' });
      }

      const doc = snapshot.docs[0];
      const data = doc.data();

      if (data.expiresAt.toDate() < new Date()) {
        return res.status(400).json({ error: 'Código expirado' });
      }

      // Mark as verified
      await db.collection('email_verifications').doc(doc.id).update({
        verified: true,
        verifiedAt: admin.firestore.FieldValue.serverTimestamp()
      });

      return res.status(200).json({
        success: true,
        message: 'Email verificado com sucesso'
      });

    } catch (error) {
      console.error('Erro ao verificar código:', error);
      return res.status(500).json({
        error: 'Falha ao verificar código',
        details: process.env.NODE_ENV === 'development' ? error.message : undefined
      });
    }
  });
});
