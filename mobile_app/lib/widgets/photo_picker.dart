import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

Future<String?> _validateImage(XFile file) async {
  final ext = file.path.split(".").last.toLowerCase();

  if (!["jpg", "jpeg", "png"].contains(ext)) {
    return "Lütfen jpg, jpeg veya png formatında bir fotoğraf seçin.";
  }

  final bytes = await file.readAsBytes();

  if (bytes.length > 10 * 1024 * 1024) {
    return "Lütfen 10MB'den küçük bir fotoğraf seçin.";
  }

  try {
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();

    final w = frame.image.width;
    final h = frame.image.height;

    frame.image.dispose();
    codec.dispose();

    if (w < 300 || h < 300) {
      return "Lütfen en az 300x300 piksel boyutunda bir fotoğraf seçin.";
    }
  } catch (_) {
    return "Fotoğraf okunamadı.";
  }

  return null;
}

/// Galeriden fotoğraf seçtirir ve kare kırptırır; vazgeçilirse null döner.
Future<String?> pickSquarePhoto(BuildContext context) async {
  final picked = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 1024,
    maxHeight: 1024,
    imageQuality: 85,
  );

  if (picked == null) return null;

  final error = await _validateImage(picked);

  if (!context.mounted) return null;

  if (error != null) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    return null;
  }

  final colors = Theme.of(context).colorScheme;
  final cropped = await ImageCropper().cropImage(
    sourcePath: picked.path,
    aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
    uiSettings: [
      AndroidUiSettings(
        toolbarTitle: 'Fotoğrafı kırp',
        statusBarLight: false,
        toolbarColor: colors.primary,
        toolbarWidgetColor: colors.onPrimary,
        activeControlsWidgetColor: colors.primary,
        lockAspectRatio: true,
      ),
    ],
  );

  return cropped?.path;
}
