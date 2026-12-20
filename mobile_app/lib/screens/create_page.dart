import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../widgets/photo_picker.dart';
import '../widgets/stitch_motif.dart';
import 'result_page.dart';

class CreatePage extends StatefulWidget {
  const CreatePage({super.key});

  @override
  State<CreatePage> createState() => _CreatePageState();
}

class _CreatePageState extends State<CreatePage> {
  XFile? _image;

  Future<void> _pickImage() async {
    final path = await pickSquarePhoto(context);
    if (path == null || !mounted) return;
    setState(() {
      _image = XFile(path);
    });
  }

  void _clearImage() {
    setState(() {
      _image = null;
    });
  }

  void _startAnalysis() {
    if (_image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen önce bir fotoğraf seçin.')),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ResultPage(imagePath: _image!.path),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = _image != null;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Yeni model')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SizedBox(
              height: 320,
              child: Card(
                margin: EdgeInsets.zero,
                child: InkWell(
                  onTap: _pickImage,
                  child: hasImage
                      ? Image.file(File(_image!.path), fit: BoxFit.contain)
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            StitchMotif(
                              pattern: logoPattern,
                              color: colors.primary.withValues(alpha: 0.35),
                              size: 120,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Henüz fotoğraf seçilmedi',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text('Tepeden ve aydınlık çekilmiş olsun'),
                          ],
                        ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (hasImage) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Değiştir'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _clearImage,
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Kaldır'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _startAnalysis,
                child: const Text('Analizi başlat'),
              ),
            ] else ...[
              FilledButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Galeriden fotoğraf seç'),
              ),
              const SizedBox(height: 12),
              // Fotoğraf yokken basılırsa kullanıcıyı uyarır.
              OutlinedButton(
                onPressed: _startAnalysis,
                child: const Text('Analizi başlat'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
