import 'dart:io';
import 'package:flutter/material.dart';
import '../services/profile_store.dart';
import '../styles.dart';

class UserAvatar extends StatelessWidget {
  final double size;
  final File? file;

  const UserAvatar({super.key, required this.size, this.file});

  Widget _fallback() {
    return Icon(
      Icons.person_outline,
      size: size * 0.5,
      color: Styles.grayDark,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Styles.bgGray,
      ),
      child: file != null
          ? Image.file(
              file!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _fallback(),
            )
          : _fallback(),
    );
  }
}

class CurrentUserAvatar extends StatefulWidget {
  final double size;

  const CurrentUserAvatar({super.key, required this.size});

  @override
  State<CurrentUserAvatar> createState() => _CurrentUserAvatarState();
}

class _CurrentUserAvatarState extends State<CurrentUserAvatar> {
  @override
  void initState() {
    super.initState();
    ProfileStore.instance.ensureLoaded();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ProfileStore.instance,
      builder: (context, child) {
        return UserAvatar(
          size: widget.size,
          file: ProfileStore.instance.photo,
        );
      },
    );
  }
}