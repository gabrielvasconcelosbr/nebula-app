import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/photo_flow.dart';
import '../services/profile_store.dart';
import '../styles.dart';
import 'back_icon.dart';
import 'user_avatar.dart';

class ProfileTopBar extends StatelessWidget {
  final String title;
  final VoidCallback onBack;
  final VoidCallback? onSettings;

  const ProfileTopBar({
    super.key,
    required this.onBack,
    this.onSettings,
    this.title = 'Meu Perfil',
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: onBack,
              icon: const BackIcon(size: 20),
              color: Styles.whitePrimary,
              tooltip: 'Voltar',
            ),
          ),
          Text(
            title,
            style: GoogleFonts.poppins(
              color: Styles.whitePrimary,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (onSettings != null)
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                onPressed: onSettings,
                icon: const Icon(Icons.settings_outlined, size: 24),
                color: Styles.whitePrimary,
                tooltip: 'Configurações',
              ),
            ),
        ],
      ),
    );
  }
}

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => changeProfilePhoto(context),
          child: const Stack(
            children: [
              CurrentUserAvatar(size: 125),
              Positioned(right: 2, bottom: 2, child: _CameraBadge()),
            ],
          ),
        ),
        const SizedBox(height: 48),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ListenableBuilder(
            listenable: ProfileStore.instance,
            builder: (context, child) {
              return Text(
                ProfileStore.instance.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: Styles.whitePrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CameraBadge extends StatelessWidget {
  const _CameraBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Styles.bgBlack, width: 3),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Styles.purpleLight, Styles.purplePrimary],
        ),
      ),
      child: const Icon(
        Icons.photo_camera_outlined,
        size: 15,
        color: Colors.white,
      ),
    );
  }
}