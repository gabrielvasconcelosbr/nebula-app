import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../styles.dart';
import '../widgets/back_icon.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const List<(String, String)> _sections = [
    (
      'Sobre esta política',
      'Esta política explica quais dados o Nebula usa, para que usamos e como você pode controlá-los. Ela segue os princípios da Lei Geral de Proteção de Dados (LGPD).',
    ),
    (
      'Dados que coletamos',
      '• E-mail e senha, para criar e acessar sua conta. A senha é guardada de forma protegida pelo serviço de autenticação, e nós não temos acesso a ela.\n• Nome, informado por você, usado para saudar você na Home e no perfil.\n• Foto de perfil, opcional, que fica salva apenas no seu aparelho.\n• Respostas do quiz (perfil, objetivo, tempo diário, área de interesse, nível e humor), usadas para personalizar seu conteúdo.\n• Se você entrar com o Google, recebemos seu nome, e-mail e um identificador da conta.',
    ),
    (
      'Para que usamos',
      'Criar e manter sua conta, personalizar trilhas e conteúdos de estudo e exibir seu nome e sua foto no aplicativo. Não vendemos seus dados e não os usamos para publicidade.',
    ),
    (
      'Onde os dados ficam',
      'A autenticação (e-mail, senha e login com Google) é feita pelo Firebase Authentication, serviço do Google. Nesta versão, sua foto e as respostas do quiz ficam salvas no seu aparelho. Quando o servidor do Nebula estiver disponível, informaremos aqui quais dados passam a ser guardados nele.',
    ),
    (
      'Currículo e portfólio',
      'Se você optar por enviar um currículo ou um portfólio, pediremos seu consentimento antes de enviar ou analisar o material. O arquivo original será descartado depois da extração das informações, e mantemos apenas o perfil derivado.',
    ),
    (
      'Seus direitos',
      'Você pode pedir a confirmação do tratamento dos seus dados, o acesso a eles, a correção de dados incorretos e a eliminação dos dados. No aplicativo, você corrige seu nome e sua foto em Perfil > Configurações > Editar perfil, e exclui sua conta e seus dados em Perfil > Configurações > Excluir conta. Para outros pedidos, fale com a gente pelo contato abaixo.',
    ),
    (
      'Por quanto tempo guardamos',
      'Mantemos seus dados enquanto sua conta existir. Ao excluir a conta, apagamos o acesso, seu nome e os dados guardados no aparelho.',
    ),
    (
      'Segurança',
      'A comunicação entre o aplicativo e os serviços usa conexão criptografada (HTTPS).',
    ),
    (
      'Mudanças nesta política',
      'Podemos atualizar esta política. Quando houver mudanças importantes, avisaremos no aplicativo.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Styles.bgBlack,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 16, top: 8),
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const BackIcon(size: 20),
                  color: Styles.whitePrimary,
                  tooltip: 'Voltar',
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Text(
                  'Política de\nPrivacidade',
                  style: GoogleFonts.poppins(
                    color: Styles.whitePrimary,
                    fontSize: 30,
                    fontWeight: FontWeight.w500,
                    height: 1.2,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final section in _sections) ...[
                      Text(
                        section.$1,
                        style: GoogleFonts.poppins(
                          color: Styles.whitePrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        section.$2,
                        style: GoogleFonts.poppins(
                          color: Styles.graySecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w300,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}