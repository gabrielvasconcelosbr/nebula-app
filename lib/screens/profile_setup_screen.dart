import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_service.dart';
import '../services/photo_flow.dart';
import '../services/profile_store.dart';
import '../services/start_flow.dart';
import '../styles.dart';
import '../widgets/profile_header.dart';
import '../widgets/user_avatar.dart';
import 'password_reset_sent_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  final bool isEditing;

  const ProfileSetupScreen({super.key, this.isEditing = false});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final FocusNode _lastNameFocus = FocusNode();

  XFile? _newPhoto;
  bool _removePhoto = false;
  bool _isSaving = false;
  bool _isSendingReset = false;

  @override
  void initState() {
    super.initState();

    final currentName = AuthService.currentUser?.displayName?.trim();
    if (currentName != null && currentName.isNotEmpty) {
      final parts = currentName.split(RegExp(r'\s+'));
      _firstNameController.text = parts.first;
      _lastNameController.text = parts.skip(1).join(' ');
    }

    ProfileStore.instance.ensureLoaded();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _lastNameFocus.dispose();
    super.dispose();
  }

  File? get _displayedPhoto {
    if (_removePhoto) return null;
    if (_newPhoto != null) return File(_newPhoto!.path);
    return ProfileStore.instance.photo;
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _changePhoto() async {
    final result = await pickProfilePhoto(
      context,
      hasPhoto: _displayedPhoto != null,
    );

    if (result == null || !mounted) return;

    setState(() {
      if (result.remove) {
        _newPhoto = null;
        _removePhoto = true;
      } else {
        _newPhoto = result.file;
        _removePhoto = false;
      }
    });
  }

  Future<void> _changePassword() async {
    final email = AuthService.currentUser?.email;
    if (email == null || _isSendingReset) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Styles.bgGray,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Alterar senha?',
            style: GoogleFonts.poppins(
              color: Styles.whitePrimary,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          content: Text(
            'Enviaremos um link para $email. Por ele você cria uma nova senha.',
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
                'Enviar link',
                style: GoogleFonts.poppins(
                  color: Styles.purpleLight,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isSendingReset = true);

    try {
      await AuthService.sendPasswordReset(email);
      if (!mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PasswordResetSentScreen(
            email: email,
            backLabel: 'Voltar',
            popToRoot: false,
          ),
        ),
      );
    } on FirebaseAuthException catch (e) {
      final message = AuthService.messageFor(e);
      if (message != null) _showMessage(message);
    } catch (_) {
      _showMessage('Não foi possível enviar o link. Tente novamente.');
    } finally {
      if (mounted) setState(() => _isSendingReset = false);
    }
  }

  Future<void> _handleSave() async {
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();

    if (firstName.isEmpty || lastName.isEmpty) {
      _showMessage('Digite seu nome e sobrenome.');
      return;
    }

    final name = '$firstName $lastName'.replaceAll(RegExp(r'\s+'), ' ');

    setState(() => _isSaving = true);

    try {
      await ProfileStore.instance.save(
        name: name,
        newPhoto: _newPhoto,
        removePhoto: _removePhoto,
      );

      if (!mounted) return;

      if (widget.isEditing) {
        Navigator.pop(context);
      } else {
        await StartFlow.go(context);
      }
    } catch (_) {
      _showMessage('Não foi possível salvar. Tente novamente.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Styles.bgBlack,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              if (widget.isEditing) ...[
                const SizedBox(height: 36),
                Padding(
                  padding: const EdgeInsets.only(left: 16, right: 8),
                  child: ProfileTopBar(
                    title: 'Editar perfil',
                    onBack: () => Navigator.pop(context),
                  ),
                ),
                const SizedBox(height: 40),
              ] else ...[
                const SizedBox(height: 16),
                _buildBrand(),
                const SizedBox(height: 48),
                _buildHeadline(),
                const SizedBox(height: 36),
              ],
              _buildPhotoUploader(),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _buildNameFields(),
              ),
              if (widget.isEditing) ...[
                const SizedBox(height: 28),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _buildAccountSection(),
                ),
              ],
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _buildSubmitButton(),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBrand() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/img/nebula-icon.png',
              width: 32,
              height: 32,
            ),
            const SizedBox(width: 10),
            Text(
              "NEBULA",
              style: GoogleFonts.unbounded(
                color: Styles.whitePrimary,
                fontSize: 14,
                fontWeight: FontWeight.w400,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeadline() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Text(
            "Qual é o seu\nnome e sobrenome?",
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Styles.whitePrimary,
              fontSize: 22,
              fontWeight: FontWeight.w300,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Seu nome aparece na Home e no seu perfil.",
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Styles.graySecondary,
              fontSize: 12,
              fontWeight: FontWeight.w300,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoUploader() {
    return ListenableBuilder(
      listenable: ProfileStore.instance,
      builder: (context, child) {
        final photo = _displayedPhoto;

        return Column(
          children: [
            GestureDetector(
              onTap: _isSaving ? null : _changePhoto,
              child: SizedBox(
                width: 125,
                height: 125,
                child: photo != null
                    ? Stack(
                        children: [
                          UserAvatar(size: 125, file: photo),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Styles.bgBlack,
                                  width: 3,
                                ),
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Styles.purpleLight,
                                    Styles.purplePrimary,
                                  ],
                                ),
                              ),
                              child: const Icon(
                                Icons.edit_outlined,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      )
                    : CustomPaint(
                        painter: _DashedCirclePainter(
                          color: Styles.purplePrimary,
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.add_a_photo_outlined,
                            size: 30,
                            color: Styles.purpleLight,
                          ),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              photo != null ? 'Alterar foto' : 'Adicionar foto',
              style: GoogleFonts.poppins(
                color: Styles.whitePrimary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (photo == null)
              Text(
                'Opcional',
                style: GoogleFonts.poppins(
                  color: Styles.graySecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w300,
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildNameFields() {
    return Column(
      children: [
        _buildTextField(
          controller: _firstNameController,
          hint: "Nome",
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => _lastNameFocus.requestFocus(),
        ),
        const SizedBox(height: 24),
        _buildTextField(
          controller: _lastNameController,
          hint: "Sobrenome",
          focusNode: _lastNameFocus,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _handleSave(),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required TextInputAction textInputAction,
    required ValueChanged<String> onSubmitted,
    FocusNode? focusNode,
  }) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      maxLength: 30,
      textCapitalization: TextCapitalization.words,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      style: GoogleFonts.poppins(color: Styles.whitePrimary, fontSize: 13),
      decoration: InputDecoration(
        counterText: '',
        prefixIcon: const Icon(
          Icons.person_outline,
          color: Styles.grayDark,
          size: 20,
        ),
        hintText: hint,
        hintStyle: GoogleFonts.poppins(color: Styles.grayDark, fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        isDense: true,
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Styles.grayDark),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Styles.purplePrimary),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          colors: [Styles.purplePrimary, Styles.purpleSecondary],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _isSaving ? null : _handleSave,
          child: Center(
            child: _isSaving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    widget.isEditing ? "Salvar" : "Continuar",
                    style: GoogleFonts.poppins(
                      color: Styles.whitePrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildAccountSection() {
    final email = AuthService.currentUser?.email ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildAccountRow(
          icon: Icons.alternate_email,
          label: email.isEmpty ? 'Sem e-mail cadastrado' : email,
          muted: true,
        ),
        if (AuthService.usesPassword)
          _buildAccountRow(
            icon: Icons.lock_outline,
            label: 'Alterar senha',
            onTap: _isSendingReset ? null : _changePassword,
            trailing: _isSendingReset
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Styles.purpleLight,
                    ),
                  )
                : const Icon(
                    Icons.chevron_right_rounded,
                    color: Styles.graySecondary,
                    size: 22,
                  ),
          )
        else
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              'Você entra com o Google. A senha é gerenciada pela sua conta Google.',
              style: GoogleFonts.poppins(
                color: Styles.graySecondary,
                fontSize: 11,
                fontWeight: FontWeight.w300,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAccountRow({
    required IconData icon,
    required String label,
    bool muted = false,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Styles.grayDark)),
        ),
        child: Row(
          children: [
            Icon(icon, color: Styles.grayDark, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  color: muted ? Styles.graySecondary : Styles.whitePrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  final Color color;

  _DashedCirclePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..addOval(
        Rect.fromLTWH(0.75, 0.75, size.width - 1.5, size.height - 1.5),
      );

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 6), paint);
        distance += 11;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}