import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import '../models/soft_skill.dart';
import '../services/soft_skill_store.dart';
import '../styles.dart';
import '../widgets/back_icon.dart';
import '../widgets/gradient_action_button.dart';

class SoftSkillPlayerScreen extends StatefulWidget {
  final SoftSkill skill;
  final SoftSkillModule module;

  const SoftSkillPlayerScreen({super.key, required this.skill, required this.module});

  @override
  State<SoftSkillPlayerScreen> createState() => _SoftSkillPlayerScreenState();
}

class _SoftSkillPlayerScreenState extends State<SoftSkillPlayerScreen> {
  static const Color _cardColor = Color(0xFF252527);
  static const Color _lineColor = Color(0xFF3C3C44);
  static const Color _doneColor = Color(0xFF587DBD);

  late SoftSkillModule _module;
  YoutubePlayerController? _controller;
  StreamSubscription<YoutubePlayerValue>? _subscription;
  Timer? _watchdog;
  YoutubeError _error = YoutubeError.none;
  bool _endedHandled = false;
  bool _gotEvent = false;
  bool _stalled = false;

  SoftSkill get _skill => widget.skill;

  int get _index => _skill.modules.indexWhere((item) => item.id == _module.id);

  SoftSkillModule? get _next {
    final index = _index;

    if (index < 0 || index + 1 >= _skill.modules.length) return null;

    return _skill.modules[index + 1];
  }

  SoftSkillModule? get _previous {
    final index = _index;

    return index > 0 ? _skill.modules[index - 1] : null;
  }

  @override
  void initState() {
    super.initState();
    _module = widget.module;
    SoftSkillStore.instance.start(_skill.id);

    final videoId = _module.videoId;

    if (_module.hasVideo && videoId != null) _createController(videoId);
  }

  @override
  void dispose() {
    _watchdog?.cancel();
    _subscription?.cancel();
    _controller?.close();
    super.dispose();
  }

  void _createController(String videoId) {
    final controller = YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        strictRelatedVideos: true,
        captionLanguage: 'pt',
        interfaceLanguage: 'pt',
        origin: 'https://www.youtube-nocookie.com',
      ),
    );

    _controller = controller;
    _subscription = controller.listen(_onValue);
    _startWatchdog();
  }

  void _startWatchdog() {
    _watchdog?.cancel();
    _gotEvent = false;
    _watchdog = Timer(const Duration(seconds: 12), () {
      if (!mounted || _gotEvent) return;

      setState(() => _stalled = true);
    });
  }

  Future<void> _recreate() async {
    final videoId = _module.videoId;

    if (videoId == null) return;

    _watchdog?.cancel();
    await _subscription?.cancel();

    final old = _controller;

    if (!mounted) return;

    setState(() {
      _controller = null;
      _error = YoutubeError.none;
      _stalled = false;
      _endedHandled = false;
    });

    await old?.close();

    if (!mounted) return;

    setState(() => _createController(videoId));
  }

  void _onValue(YoutubePlayerValue value) {
    if (!mounted) return;

    debugPrint('player: ${value.playerState} erro=${value.error}');

    _gotEvent = true;
    _watchdog?.cancel();

    if (_stalled) setState(() => _stalled = false);

    if (value.hasError && value.error != _error) {
      setState(() => _error = value.error);
      return;
    }

    if (!value.hasError && _error != YoutubeError.none && value.playerState == PlayerState.playing) {
      setState(() => _error = YoutubeError.none);
    }

    if (value.playerState == PlayerState.ended) _onEnded();
  }

  Future<void> _onEnded() async {
    if (_endedHandled) return;

    _endedHandled = true;

    await SoftSkillStore.instance.setModuleDone(_skill, _module, true);
  }

  Future<void> _toggleDone() async {
    final store = SoftSkillStore.instance;

    await store.setModuleDone(_skill, _module, !store.isModuleDone(_module.id));
  }

  void _switchTo(SoftSkillModule module) {
    final videoId = module.videoId;

    setState(() {
      _module = module;
      _error = YoutubeError.none;
      _stalled = false;
      _endedHandled = false;
    });

    SoftSkillStore.instance.start(_skill.id);

    if (!module.hasVideo || videoId == null) {
      _controller?.stopVideo();
      return;
    }

    final controller = _controller;

    if (controller == null) {
      setState(() => _createController(videoId));
    } else {
      controller.loadVideoById(videoId: videoId);
      _startWatchdog();
    }
  }

  Future<void> _openOnYoutube() async {
    final url = _module.videoUrl;

    if (url == null) return;

    bool opened = false;

    try {
      opened = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }

    if (opened || !mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Não foi possível abrir o YouTube.')));
  }

  Widget _fallbackActions() {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        _buildSmallButton('Tentar de novo', _recreate),
        _buildSmallButton('Abrir no YouTube', _openOnYoutube),
      ],
    );
  }

  Future<void> _copy(String? text, String message) async {
    if (text == null) return;

    await Clipboard.setData(ClipboardData(text: text));

    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String get _errorMessage {
    switch (_error) {
      case YoutubeError.notEmbeddable:
      case YoutubeError.sameAsNotEmbeddable:
      case YoutubeError.sameAsNotEmbeddable2:
        return 'O autor deste vídeo não permite exibi-lo dentro de outros aplicativos.';
      case YoutubeError.videoNotFound:
      case YoutubeError.cannotFindVideo:
        return 'Este vídeo não está mais disponível no YouTube.';
      default:
        return 'Não foi possível carregar o vídeo. Verifique sua conexão e tente de novo.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Styles.bgBlack,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            _buildPlayerArea(),
            Expanded(
              child: ListenableBuilder(
                listenable: SoftSkillStore.instance,
                builder: (context, child) => _buildDetails(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          const SizedBox(width: 12),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const BackIcon(size: 20),
            tooltip: 'Voltar',
          ),
          Expanded(
            child: Text(
              _skill.title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                color: Styles.whitePrimary,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 60),
        ],
      ),
    );
  }

  Widget _buildPlayerArea() {
    final controller = _controller;

    if (!_module.hasVideo) {
      return _buildMessageBox(
        icon: Icons.video_library_outlined,
        message: 'O vídeo deste módulo ainda não foi adicionado.',
      );
    }

    if (controller == null) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: Container(
          color: _cardColor,
          alignment: Alignment.center,
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: Styles.purpleLight),
          ),
        ),
      );
    }

    if (_error != YoutubeError.none) {
      return _buildMessageBox(
        icon: Icons.error_outline,
        message: _errorMessage,
        action: _fallbackActions(),
      );
    }

    if (_stalled) {
      return _buildMessageBox(
        icon: Icons.wifi_off_outlined,
        message: 'O vídeo demorou para iniciar. Verifique sua conexão e tente de novo.',
        action: _fallbackActions(),
      );
    }

    return YoutubePlayer(controller: controller, aspectRatio: 16 / 9);
  }

  Widget _buildMessageBox({required IconData icon, required String message, Widget? action}) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        color: _cardColor,
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 34, color: Styles.graySecondary),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Styles.whitePrimary,
                fontSize: 12.5,
                fontWeight: FontWeight.w300,
                height: 1.5,
              ),
            ),
            if (action != null) ...[const SizedBox(height: 12), action],
          ],
        ),
      ),
    );
  }

  Widget _buildSmallButton(String label, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Styles.purpleLight, width: 1.2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: Text(
            label,
            style: GoogleFonts.poppins(
              color: Styles.purpleLight,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetails() {
    final store = SoftSkillStore.instance;
    final done = store.isModuleDone(_module.id);
    final next = _next;
    final previous = _previous;
    final seconds = _module.seconds;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Módulo ${_index + 1} de ${_skill.modules.length} · ${formatSoftSkillDuration(seconds)}',
            style: GoogleFonts.poppins(
              color: Styles.graySecondary,
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _module.title,
            style: GoogleFonts.poppins(
              color: Styles.whitePrimary,
              fontSize: 20,
              fontWeight: FontWeight.w500,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 22),
          GradientActionButton(
            label: next == null ? 'Voltar para o curso' : 'Próximo módulo',
            showArrow: next != null,
            onPressed: next == null ? () => Navigator.pop(context) : () => _switchTo(next),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildToggleDone(done)),
              if (previous != null) ...[
                const SizedBox(width: 12),
                Expanded(child: _buildPreviousButton(previous)),
              ],
            ],
          ),
          const SizedBox(height: 26),
          _buildCredit(),
        ],
      ),
    );
  }

  Widget _buildToggleDone(bool done) {
    return Semantics(
      button: true,
      toggled: done,
      label: done ? 'Módulo concluído. Toque para desmarcar' : 'Marcar módulo como concluído',
      excludeSemantics: true,
      onTap: _toggleDone,
      child: Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: done ? _doneColor : _lineColor, width: 1.2),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _toggleDone,
          child: SizedBox(
            height: 46,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  done ? Icons.check_circle : Icons.check_circle_outline,
                  size: 18,
                  color: done ? _doneColor : Styles.whitePrimary,
                ),
                const SizedBox(width: 8),
                Text(
                  done ? 'Concluída' : 'Concluir',
                  style: GoogleFonts.poppins(
                    color: done ? _doneColor : Styles.whitePrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPreviousButton(SoftSkillModule previous) {
    return Semantics(
      button: true,
      label: 'Módulo anterior: ${previous.title}',
      excludeSemantics: true,
      onTap: () => _switchTo(previous),
      child: Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: _lineColor, width: 1.2),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _switchTo(previous),
          child: SizedBox(
            height: 46,
            child: Center(
              child: Text(
                'Módulo anterior',
                style: GoogleFonts.poppins(
                  color: Styles.whitePrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCredit() {
    final author = _module.author;
    final videoTitle = _module.videoTitle;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _lineColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            author == null ? 'Conteúdo do YouTube' : 'Conteúdo de $author',
            style: GoogleFonts.poppins(
              color: Styles.whitePrimary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (videoTitle != null) ...[
            const SizedBox(height: 4),
            Text(
              videoTitle,
              style: GoogleFonts.poppins(
                color: Styles.graySecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w400,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            'Este módulo é um vídeo do YouTube, exibido pelo player oficial. Os direitos pertencem ao autor.',
            style: GoogleFonts.poppins(
              color: Styles.graySecondary,
              fontSize: 11.5,
              fontWeight: FontWeight.w300,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 12),
          _buildLinkAction('Abrir no YouTube', _openOnYoutube),
          _buildLinkAction('Copiar link do vídeo', () => _copy(_module.videoUrl, 'Link do vídeo copiado.')),
        ],
      ),
    );
  }

  Widget _buildLinkAction(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.link, size: 16, color: Styles.purpleLight),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: Styles.purpleLight,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}