// functions/send_verification_email.js
// Firebase Cloud Function - AWS SES Integration
// Envia email de verificação via AWS SES

const functions = require('firebase-functions');
const admin = require('firebase-admin');
const AWS = require('aws-sdk');

// Inicializar Firebase Admin SDK
if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

// Configurar AWS SES com credenciais de environment variables
const ses = new AWS.SES({
  accessKeyId: process.env.AWS_ACCESS_KEY_ID,
  secretAccessKey: process.env.AWS_SECRET_ACCESS_KEY,
  region: process.env.AWS_REGION || 'us-east-1',
});

/**
 * Envia email de verificação com código de 4 dígitos via AWS SES
 * 
 * POST /send_verification_email
 * Body: {
 *   email: "usuario@email.com",
 *   code: "1234",
 *   displayName?: "João Silva" (opcional)
 * }
 */
exports.send_verification_email = functions.https.onRequest(
  async (req, res) => {
    // Permitir CORS
    res.set('Access-Control-Allow-Origin', '*');
    res.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    res.set('Access-Control-Allow-Headers', 'Content-Type');

    // Handle preflight
    if (req.method === 'OPTIONS') {
      res.status(204).send('');
      return;
    }

    try {
      const { email, code, displayName } = req.body;

      // Validações
      if (!email || !code) {
        return res.status(400).json({
          success: false,
          error: 'Email e código são obrigatórios',
        });
      }

      if (code.length !== 4 || !/^\d{4}$/.test(code)) {
        return res.status(400).json({
          success: false,
          error: 'Código deve ter 4 dígitos',
        });
      }

      // Preparar email
      const senderEmail = process.env.AWS_SES_SENDER_EMAIL || 'noreply@notopo.com';
      const userName = displayName || email.split('@')[0];

      const params = {
        Source: senderEmail,
        Destination: {
          ToAddresses: [email],
        },
        Message: {
          Subject: {
            Data: 'Seu código de verificação - No Topo',
            Charset: 'UTF-8',
          },
          Body: {
            Html: {
              Data: generateEmailHTML(code, userName),
              Charset: 'UTF-8',
            },
            Text: {
              Data: generateEmailText(code, userName),
              Charset: 'UTF-8',
            },
          },
        },
        ConfigurationSetName: 'notopo-email-events', // Opcional: rastreamento
      };

      // Enviar email via AWS SES
      const result = await ses.sendEmail(params).promise();

      console.log(`Email enviado para ${email}, MessageId: ${result.MessageId}`);

      // Registrar no Firestore (opcional)
      await db.collection('email_logs').add({
        email,
        code,
        messageId: result.MessageId,
        sentAt: admin.firestore.FieldValue.serverTimestamp(),
        status: 'sent',
      });

      res.status(200).json({
        success: true,
        message: 'Email enviado com sucesso',
        messageId: result.MessageId,
      });
    } catch (error) {
      console.error('Erro ao enviar email:', error);

      // Log do erro
      await db.collection('email_errors').add({
        error: error.message,
        code: error.code,
        timestamp: admin.firestore.FieldValue.serverTimestamp(),
      });

      res.status(500).json({
        success: false,
        error: 'Erro ao enviar email: ' + error.message,
      });
    }
  }
);

/**
 * Gera HTML do email
 */
function generateEmailHTML(code, userName) {
  return `
    <!DOCTYPE html>
    <html>
      <head>
        <meta charset="UTF-8">
        <style>
          body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            line-height: 1.6;
            color: #333;
          }
          .container {
            max-width: 600px;
            margin: 0 auto;
            padding: 20px;
            background-color: #f9f9f9;
          }
          .header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 30px;
            text-align: center;
            border-radius: 10px 10px 0 0;
          }
          .header h1 {
            margin: 0;
            font-size: 28px;
          }
          .content {
            background: white;
            padding: 30px;
            border-radius: 0 0 10px 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
          }
          .code-box {
            background-color: #f0f0f0;
            border: 2px solid #667eea;
            border-radius: 8px;
            padding: 20px;
            text-align: center;
            margin: 20px 0;
          }
          .code {
            font-size: 48px;
            font-weight: bold;
            letter-spacing: 10px;
            color: #667eea;
            font-family: 'Courier New', monospace;
          }
          .warning {
            background-color: #fff3cd;
            border-left: 4px solid #ffc107;
            padding: 15px;
            margin: 20px 0;
            border-radius: 4px;
          }
          .footer {
            text-align: center;
            margin-top: 20px;
            font-size: 12px;
            color: #999;
          }
          .button {
            display: inline-block;
            background-color: #667eea;
            color: white;
            padding: 12px 30px;
            text-decoration: none;
            border-radius: 5px;
            margin: 20px 0;
          }
        </style>
      </head>
      <body>
        <div class="container">
          <div class="header">
            <h1>🏆 No Topo</h1>
            <p>Verificação de Email</p>
          </div>
          
          <div class="content">
            <p>Olá <strong>${userName}</strong>,</p>
            
            <p>Você solicitou a verificação de seu email para acessar a plataforma No Topo.</p>
            
            <p><strong>Use o código abaixo para completar o registro:</strong></p>
            
            <div class="code-box">
              <div class="code">${code}</div>
            </div>
            
            <p style="text-align: center; font-size: 14px; color: #666;">
              Este código expires em <strong>10 minutos</strong>
            </p>
            
            <div class="warning">
              <strong>⚠️ Segurança:</strong> Nunca compartilhe este código com ninguém. 
              A equipe No Topo nunca pedirá seu código por email ou telefone.
            </div>
            
            <p>Se você não solicitou este código, pode ignorar este email.</p>
            
            <div class="footer">
              <p>© 2026 No Topo - Plataforma de Rankings</p>
              <p>Este é um email automático, por favor não responda.</p>
            </div>
          </div>
        </div>
      </body>
    </html>
  `;
}

/**
 * Gera texto plano do email
 */
function generateEmailText(code, userName) {
  return `
Olá ${userName},

Você solicitou a verificação de seu email para acessar a plataforma No Topo.

Use o código abaixo para completar o registro:

${code}

Este código expira em 10 minutos.

SEGURANÇA: Nunca compartilhe este código com ninguém. 
A equipe No Topo nunca pedirá seu código por email ou telefone.

Se você não solicitou este código, pode ignorar este email.

© 2026 No Topo - Plataforma de Rankings
Este é um email automático, por favor não responda.
  `;
}

/**
 * Função agendada para limpar códigos expirados
 * Executar a cada 1 hora via Cloud Scheduler
 */
exports.cleanupExpiredCodes = functions.pubsub
  .schedule('every 1 hours')
  .onRun(async (context) => {
    try {
      const now = new Date();
      const snapshot = await db
        .collection('email_verifications')
        .where('expiresAt', '<', now)
        .get();

      let deletedCount = 0;
      for (const doc of snapshot.docs) {
        await doc.ref.delete();
        deletedCount++;
      }

      console.log(`Limpeza concluída: ${deletedCount} códigos expirados removidos`);
      return null;
    } catch (error) {
      console.error('Erro na limpeza de códigos expirados:', error);
      return null;
    }
  });
