#!/usr/bin/env node

/**
 * Validador de Credenciais AWS SES
 * Use este script para validar se suas credenciais estão corretas
 */

const AWS = require('aws-sdk');
require('dotenv').config();

console.log('🔍 Validando credenciais AWS SES...\n');

// Validar variáveis de ambiente
const requiredEnvs = [
  'AWS_ACCESS_KEY_ID',
  'AWS_SECRET_ACCESS_KEY',
  'AWS_REGION',
  'AWS_SES_SENDER_EMAIL',
];

const missingEnvs = requiredEnvs.filter(env => !process.env[env]);

if (missingEnvs.length > 0) {
  console.error('❌ Variáveis de ambiente faltando:');
  missingEnvs.forEach(env => console.error(`   - ${env}`));
  console.error('\n📝 Crie um arquivo .env com as variáveis necessárias');
  console.error('   Use como referência: .env.template\n');
  process.exit(1);
}

console.log('✅ Variáveis de ambiente encontradas');
console.log(`   AWS Region: ${process.env.AWS_REGION}`);
console.log(`   Sender Email: ${process.env.AWS_SES_SENDER_EMAIL}\n`);

// Configurar AWS SES
const ses = new AWS.SES({
  accessKeyId: process.env.AWS_ACCESS_KEY_ID,
  secretAccessKey: process.env.AWS_SECRET_ACCESS_KEY,
  region: process.env.AWS_REGION,
});

// Testar credenciais
console.log('🧪 Testando credenciais...\n');

ses.getSendQuota((err, data) => {
  if (err) {
    console.error('❌ Erro ao conectar com AWS SES:');
    console.error(`   ${err.message}\n`);
    console.error('Possíveis causas:');
    console.error('   1. Access Key ou Secret Key incorretos');
    console.error('   2. Usuário IAM não tem permissão para SES');
    console.error('   3. AWS Region incorreta\n');
    process.exit(1);
  }

  console.log('✅ Conexão com AWS SES bem-sucedida!\n');
  console.log('📊 Quota de envio:');
  console.log(`   Max/24h: ${data.Max24HourSend}`);
  console.log(`   Sent/24h: ${data.SentLast24Hour}`);
  console.log(`   Disponível hoje: ${data.Max24HourSend - data.SentLast24Hour}\n`);

  // Testar envio de email
  console.log('📧 Testando envio de email...\n');

  const testParams = {
    Source: process.env.AWS_SES_SENDER_EMAIL,
    Destination: {
      ToAddresses: [process.env.AWS_SES_SENDER_EMAIL], // Enviar para si mesmo
    },
    Message: {
      Subject: {
        Data: 'Teste de AWS SES - No Topo',
        Charset: 'UTF-8',
      },
      Body: {
        Html: {
          Data: `
            <html>
              <head></head>
              <body>
                <h2>Teste de AWS SES</h2>
                <p>Se você recebeu este email, significa que suas credenciais estão funcionando!</p>
                <p>Código de teste: <strong>1234</strong></p>
                <p>✅ Setup completo e pronto para uso</p>
              </body>
            </html>
          `,
          Charset: 'UTF-8',
        },
      },
    },
  };

  ses.sendEmail(testParams, (err, data) => {
    if (err) {
      console.error('❌ Erro ao enviar email de teste:');
      console.error(`   ${err.message}\n`);
      
      if (err.code === 'MessageRejected') {
        console.error('Possível causa: Email não está verificado no SES');
        console.error('Solução: Verifique o email em https://console.aws.amazon.com/ses\n');
      } else if (err.code === 'Throttling') {
        console.error('Possível causa: Limite de requisições excedido');
        console.error('Solução: Aguarde alguns minutos e tente novamente\n');
      }
      
      process.exit(1);
    }

    console.log('✅ Email enviado com sucesso!');
    console.log(`   Message ID: ${data.MessageId}\n`);

    console.log('🎉 Todas as validações passaram!\n');
    console.log('✨ Sua configuração AWS SES está pronta para usar.\n');
    console.log('Próximos passos:');
    console.log('   1. Deploy Cloud Function: firebase deploy --only functions');
    console.log('   2. Copie a URL da função');
    console.log('   3. Adicione ao app: lib/src/features/auth/data/datasources/google_signin_service.dart');
    console.log('   4. Recompile: flutter build web --release --web-renderer html\n');

    process.exit(0);
  });
});
