// functions/send_verification_email.js
// Firebase Cloud Function para enviar email com AWS SES (GRÁTIS)

const functions = require('firebase-functions');
const admin = require('firebase-admin');
const AWS = require('aws-sdk');

// Inicializar Firebase Admin
if (!admin.apps.length) {
  admin.initializeApp();
}

// Configurar AWS SES
const ses = new AWS.SES({
  region: 'us-east-1', // Região com free tier melhor
  accessKeyId: process.env.AWS_ACCESS_KEY_ID,
  secretAccessKey: process.env.AWS_SECRET_ACCESS_KEY,
});

const db = admin.firestore();

/**
 * Cloud Function para enviar código de verificação via email
 * FREE TIER AWS SES: 62,000 emails por mês
 */
exports.sendVerificationEmail = functions.https.onRequest(
  async (request, response) => {
    const { email, code } = request.body;

    // Validações
    if (!email || !code) {
      return response.status(400).json({
        success: false,
        error: 'Email e código são obrigatórios',
      });
    }

    try {
      // Preparar email
      const emailParams = {
        Source: process.env.SES_EMAIL_FROM || 'noreply@notopo.app',
        Destination: {
          ToAddresses: [email],
        },
        Message: {
          Subject: {
            Data: '🔐 Código de Verificação - No Topo',
            Charset: 'UTF-8',
          },
          Body: {
            Html: {
              Data: generateEmailHTML(code),
              Charset: 'UTF-8',
            },
          },
        },
      };

      // Enviar email com AWS SES
      const result = await ses.sendEmail(emailParams).promise();

      console.log(`Email enviado para ${email}. MessageId: ${result.MessageId}`);

      // Armazenar no Firestore (já armazenado pela app)
      await db.collection('email_verifications').doc(email).update({
        emailSentAt: admin.firestore.Timestamp.now(),
        messageId: result.MessageId,
      });

      return response.json({
        success: true,
        message: 'Email enviado com sucesso',
      });
    } catch (error) {
      console.error(`Erro ao enviar email: ${error}`);

      return response.status(500).json({
        success: false,
        error: error.message,
      });
    }
  }
);

/**
 * Gera HTML do email com código de verificação
 */
function generateEmailHTML(code) {
  return `
    <!DOCTYPE html>
    <html>
      <head>
        <meta charset="UTF-8">
        <style>
          body {
            font-family: Arial, sans-serif;
            background-color: #f5f5f5;
            margin: 0;
            padding: 20px;
          }
          .container {
            max-width: 500px;
            margin: 0 auto;
            background-color: #ffffff;
            border-radius: 10px;
            padding: 40px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
          }
          .header {
            text-align: center;
            margin-bottom: 30px;
          }
          .logo {
            font-size: 32px;
            font-weight: bold;
            color: #1976d2;
          }
          .title {
            font-size: 24px;
            font-weight: bold;
            color: #333;
            margin-bottom: 10px;
          }
          .subtitle {
            font-size: 14px;
            color: #666;
            margin-bottom: 30px;
          }
          .code-container {
            background-color: #f0f0f0;
            border-radius: 8px;
            padding: 20px;
            text-align: center;
            margin: 30px 0;
          }
          .code {
            font-size: 48px;
            font-weight: bold;
            color: #1976d2;
            letter-spacing: 10px;
            font-family: monospace;
          }
          .code-label {
            font-size: 12px;
            color: #999;
            margin-top: 10px;
          }
          .message {
            font-size: 14px;
            color: #666;
            margin: 20px 0;
            line-height: 1.6;
          }
          .warning {
            background-color: #fff3cd;
            border-left: 4px solid #ffc107;
            padding: 10px;
            margin: 20px 0;
            font-size: 12px;
            color: #856404;
          }
          .footer {
            text-align: center;
            font-size: 12px;
            color: #999;
            margin-top: 30px;
            border-top: 1px solid #eee;
            padding-top: 20px;
          }
          .link {
            color: #1976d2;
            text-decoration: none;
          }
        </style>
      </head>
      <body>
        <div class="container">
          <div class="header">
            <div class="logo">🚀 No Topo</div>
          </div>

          <h1 class="title">Verifique seu Email</h1>
          <p class="subtitle">Use o código abaixo para confirmar sua conta</p>

          <p class="message">
            Olá! Você está criando uma conta no No Topo. 
            Use o código de verificação abaixo para confirmar seu email.
          </p>

          <div class="code-container">
            <div class="code">${code}</div>
            <div class="code-label">Código de 4 dígitos</div>
          </div>

          <p class="message">
            Este código é válido por <strong>10 minutos</strong>. 
            Se você não solicitou este código, ignore este email.
          </p>

          <div class="warning">
            ⚠️ Nunca compartilhe este código com ninguém. A No Topo nunca pedirá seu código por email ou telefone.
          </div>

          <p class="message">
            Não conseguiu copiar o código? Não se preocupe, você pode 
            <a href="https://notopo.app/resend-code" class="link">solicitar um novo código</a>.
          </p>

          <div class="footer">
            <p>Este é um email automático. Por favor, não responda.</p>
            <p>© 2026 No Topo. Todos os direitos reservados.</p>
            <p>
              <a href="https://notopo.app/terms" class="link">Termos de Serviço</a> | 
              <a href="https://notopo.app/privacy" class="link">Política de Privacidade</a>
            </p>
          </div>
        </div>
      </body>
    </html>
  `;
}

/**
 * Limpador automático de códigos expirados
 * Executa a cada hora
 */
exports.cleanupExpiredCodes = functions.pubsub
  .schedule('every 1 hours')
  .onRun(async (context) => {
    try {
      const now = admin.firestore.Timestamp.now();
      const snapshot = await db
        .collection('email_verifications')
        .where('expiresAt', '<', now)
        .get();

      let deleted = 0;
      for (const doc of snapshot.docs) {
        await doc.ref.delete();
        deleted++;
      }

      console.log(`Limpeza concluída: ${deleted} códigos expirados deletados`);
      return null;
    } catch (error) {
      console.error('Erro ao limpar códigos expirados:', error);
      throw error;
    }
  });
