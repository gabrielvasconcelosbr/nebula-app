import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../screens/photo_crop_screen.dart';
import '../styles.dart';
import 'profile_store.dart';

enum _PhotoChoice { gallery, camera, remove }

class PhotoPickResult {
  final XFile? file;
  final bool remove;

  const PhotoPickResult({this.file, this.remove = false});
}

void _showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}

Future<PhotoPickResult?> pickProfilePhoto(
  BuildContext context, {
  required bool hasPhoto,
}) async {
  final choice = await showModalBottomSheet<_PhotoChoice>(
    context: context,
    backgroundColor: Styles.bgGray,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PhotoOption(
                icon: Icons.photo_library_outlined,
                label: 'Escolher da galeria',
                onTap: () => Navigator.pop(sheetContext, _PhotoChoice.gallery),
              ),
              _PhotoOption(
                icon: Icons.photo_camera_outlined,
                label: 'Tirar foto',
                onTap: () => Navigator.pop(sheetContext, _PhotoChoice.camera),
              ),
              if (hasPhoto)
                _PhotoOption(
                  icon: Icons.delete_outline,
                  label: 'Remover foto',
                  onTap: () => Navigator.pop(sheetContext, _PhotoChoice.remove),
                ),
            ],
          ),
        ),
      );
    },
  );

  if (choice == null || !context.mounted) return null;

  if (choice == _PhotoChoice.remove) {
    return const PhotoPickResult(remove: true);
  }

  XFile? picked;

  try {
    picked = await ImagePicker().pickImage(
      source: choice == _PhotoChoice.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 90,
    );
  } catch (_) {
    if (context.mounted) _showSnack(context, 'Não foi possível abrir a foto.');
    return null;
  }

  if (picked == null || !context.mounted) return null;

  final pickedPath = picked.path;

  final cropped = await Navigator.push<XFile>(
    context,
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (context) => PhotoCropScreen(imagePath: pickedPath),
    ),
  );

  if (cropped == null) return null;

  return PhotoPickResult(file: cropped);
}

Future<void> changeProfilePhoto(BuildContext context) async {
  final result = await pickProfilePhoto(
    context,
    hasPhoto: ProfileStore.instance.photo != null,
  );

  if (result == null || !context.mounted) return;

  final messenger = ScaffoldMessenger.of(context);

  try {
    await ProfileStore.instance.updatePhoto(
      newPhoto: result.file,
      remove: result.remove,
    );

    messenger.showSnackBar(
      SnackBar(
        content: Text(result.remove ? 'Foto removida.' : 'Foto atualizada.'),
      ),
    );
  } catch (_) {
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Não foi possível salvar a foto. Tente novamente.'),
      ),
    );
  }
}

class _PhotoOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PhotoOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: Styles.whitePrimary, size: 22),
            const SizedBox(width: 16),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: Styles.whitePrimary,
                fontSize: 15,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}