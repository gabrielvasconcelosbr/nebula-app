import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../styles.dart';
import '../widgets/back_icon.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  static const List<(String, String)> _faq = [
    (
      'Como altero meu nome ou minha foto?',
      'Toque na sua foto no Perfil para trocá-la na hora. Para mudar o nome, vá em Perfil > Configurações > Editar perfil.',
    ),
    (
      'Como altero minha senha?',
      'Em Perfil > Configurações > Editar perfil, toque em Alterar senha. Enviaremos um link para o seu e-mail, e é por ele que você cria a nova senha. Quem entra com o Google gerencia a senha na conta Google.',
    ),
    (
      'Esqueci minha senha. E agora?',
      'Na tela de login, toque em Esqueci a senha, informe seu e-mail e siga o link que enviarmos.',
    ),
    (
      'O e-mail de confirmação não chegou.',
      'Confira a caixa de spam e a de promoções. Se não estiver lá, toque em Reenviar e-mail na tela de confirmação, depois de 30 segundos.',
    ),
    (
      'Onde ficam minhas anotações e minha foto?',
      'Ficam salvas só neste aparelho. Se você trocar de celular ou reinstalar o app, elas não são transferidas.',
    ),
    (
      'Como funcionam as conquistas?',
      'Cada conquista é desbloqueada ao cumprir um objetivo. A Metas é liberada ao concluir o quiz inicial. As demais dependem do acompanhamento de estudo, que ainda está em desenvolvimento.',
    ),
    (
      'Como excluo minha conta?',
      'Em Perfil > Configurações > Excluir conta. A exclusão é permanente e apaga seu acesso e os dados guardados no aparelho.',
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
                  tooltip: 'Voltar',
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Text(
                  'Suporte',
                  style: GoogleFonts.poppins(
                    color: Styles.whitePrimary,
                    fontSize: 30,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Text(
                  'Respostas rápidas para as dúvidas mais comuns.',
                  style: GoogleFonts.poppins(
                    color: Styles.graySecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ),
              for (final item in _faq)
                _FaqTile(question: item.$1, answer: item.$2),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _FaqTile extends StatefulWidget {
  final String question;
  final String answer;

  const _FaqTile({required this.question, required this.answer});

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: () => setState(() => _open = !_open),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.question,
                    style: GoogleFonts.poppins(
                      color: Styles.whitePrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                AnimatedRotation(
                  turns: _open ? 0.25 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(
                    Icons.chevron_right_rounded,
                    color: Styles.whitePrimary,
                    size: 26,
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: _open
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
                  child: SizedBox(
                    width: double.infinity,
                    child: Text(
                      widget.answer,
                      style: GoogleFonts.poppins(
                        color: Styles.graySecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w300,
                        height: 1.6,
                      ),
                    ),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Divider(
            height: 1,
            thickness: 1,
            color: Styles.bgGray,
          ),
        ),
      ],
    );
  }
}