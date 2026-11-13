import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/note.dart';
import '../services/notes_store.dart';
import '../styles.dart';
import '../widgets/back_icon.dart';
import '../widgets/gradient_action_button.dart';

class NoteEditorScreen extends StatefulWidget {
  final Note? note;

  const NoteEditorScreen({super.key, this.note});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _controller;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.note?.text ?? '');
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canSave {
    final text = _controller.text.trim();
    final existing = widget.note;

    if (text.isEmpty) return false;
    if (existing == null) return true;

    return text != existing.text.trim();
  }

  Future<void> _saveAndClose() async {
    if (_closing) return;
    _closing = true;

    final text = _controller.text.trim();
    final existing = widget.note;

    if (existing == null) {
      if (text.isNotEmpty) {
        await NotesStore.instance.save(NotesStore.create(text));
      }
    } else if (text.isEmpty) {
      await NotesStore.instance.delete(existing.id);
    } else if (text != existing.text.trim()) {
      await NotesStore.instance.save(
        existing.copyWith(text: text, updatedAt: DateTime.now()),
      );
    }

    if (mounted) Navigator.pop(context);
  }

  Future<void> _confirmDelete() async {
    final existing = widget.note;
    if (existing == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Styles.bgGray,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Excluir anotação?',
            style: GoogleFonts.poppins(
              color: Styles.whitePrimary,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          content: Text(
            'Essa anotação será apagada.',
            style: GoogleFonts.poppins(
              color: Styles.graySecondary,
              fontSize: 13,
              fontWeight: FontWeight.w300,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'Cancelar',
                style: GoogleFonts.poppins(
                  color: Styles.graySecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                'Excluir',
                style: GoogleFonts.poppins(
                  color: const Color(0xFFE57373),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    _closing = true;
    await NotesStore.instance.delete(existing.id);

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.note;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _saveAndClose();
      },
      child: Scaffold(
        backgroundColor: Styles.bgBlack,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 8, top: 8),
                child: SizedBox(
                  height: 48,
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: _saveAndClose,
                        icon: const BackIcon(size: 20),
                        tooltip: 'Voltar',
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            existing == null ? 'Nova anotação' : 'Anotação',
                            style: GoogleFonts.poppins(
                              color: Styles.whitePrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      if (existing != null)
                        IconButton(
                          onPressed: _confirmDelete,
                          icon: const Icon(Icons.delete_outline, size: 22),
                          color: Styles.graySecondary,
                          tooltip: 'Excluir',
                        )
                      else
                        const SizedBox(width: 48),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                  child: TextField(
                    controller: _controller,
                    autofocus: existing == null,
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                    cursorColor: Styles.purpleLight,
                    style: GoogleFonts.poppins(
                      color: Styles.whitePrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w300,
                      height: 1.5,
                    ),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Escreva sua anotação...',
                      hintStyle: GoogleFonts.poppins(
                        color: Styles.grayDark,
                        fontSize: 15,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ),
                ),
              ),
              if (existing != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Editada em ${existing.updatedLabel}',
                    style: GoogleFonts.poppins(
                      color: Styles.grayDark,
                      fontSize: 11,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
                child: GradientActionButton(
                  label: existing == null ? 'Salvar' : 'Salvar alterações',
                  showArrow: false,
                  onPressed: _canSave ? _saveAndClose : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}