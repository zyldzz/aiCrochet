import 'dart:io';

import 'package:flutter/material.dart';

import '../models/pattern.dart';
import '../services/library.dart';
import '../widgets/notice_card.dart';
import '../widgets/pattern_card.dart';
import '../widgets/photo_picker.dart';

/// [sample] null ise yeni örnek model ekler.
class SampleFormPage extends StatefulWidget {
  const SampleFormPage({super.key, this.sample});

  final CrochetPattern? sample;

  @override
  State<SampleFormPage> createState() => _SampleFormPageState();
}

class _SampleFormPageState extends State<SampleFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.sample?.title);
  late final _rows = TextEditingController(
    text: widget.sample?.rows.map((r) => r.body).join('\n'),
  );
  late String _shape = widget.sample?.shape ?? 'circle';
  late String _start = widget.sample == null
      ? 'magic_ring'
      : widget.sample!.start ?? '';
  String? _photoPath;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _rows.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final path = await pickSquarePhoto(context);
    if (path == null || !mounted) return;
    setState(() {
      _photoPath = path;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    String? error;
    try {
      await saveSample(
        id: widget.sample?.id,
        name: _name.text,
        shape: _shape,
        start: _start,
        rows: _rows.text,
        imagePath: _photoPath,
      );
    } on HttpException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Kaydedilemedi, tekrar deneyin.';
    }
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _saving = false;
      _error = error;
    });
  }

  Widget _photo() {
    final sample = widget.sample;
    final path = _photoPath;
    final hasPhoto = path != null || sample?.photoUrl != null;
    return SizedBox(
      height: 180,
      child: Card(
        margin: EdgeInsets.zero,
        child: InkWell(
          onTap: _pickPhoto,
          child: !hasPhoto
              ? const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_photo_alternate_outlined, size: 40),
                    SizedBox(height: 8),
                    Text('Fotoğraf ekle (isteğe bağlı)'),
                  ],
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    if (path != null)
                      Image.file(File(path), fit: BoxFit.cover)
                    else
                      PatternPhoto(pattern: sample!),
                    const Positioned(
                      right: 10,
                      bottom: 10,
                      child: Chip(label: Text('Değiştir')),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.sample == null ? 'Yeni örnek model' : 'Örnek modeli düzenle',
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _photo(),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _name,
                  maxLength: 60,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Model adı'),
                  validator: (v) =>
                      v!.trim().isEmpty ? 'Model adı boş olamaz.' : null,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField(
                  initialValue: _shape,
                  decoration: const InputDecoration(labelText: 'Şekil'),
                  items: [
                    for (final MapEntry(:key, :value) in shapeNames.entries)
                      DropdownMenuItem(value: key, child: Text(value)),
                  ],
                  onChanged: (value) => _shape = value!,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField(
                  initialValue: _start,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Başlangıç'),
                  items: const [
                    DropdownMenuItem(
                      value: 'magic_ring',
                      child: Text('Sihirli halka (magic ring)'),
                    ),
                    DropdownMenuItem(
                      value: 'foundation_chain',
                      child: Text('Başlangıç zinciri (foundation chain)'),
                    ),
                    DropdownMenuItem(value: '', child: Text('Belirtme')),
                  ],
                  onChanged: (value) => _start = value!,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _rows,
                  minLines: 6,
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'Sıralar (her satıra bir sıra)',
                    hintText: 'Örnek:\n6 sc\n6 inc\n(1 sc, 1 inc) x6',
                    alignLabelWithHint: true,
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    helperText:
                        'ch zincir, sc tek tığ, hdc yarım direk, dc direk, '
                        'tr çift dolamalı direk, inc artış, dec azaltma',
                    helperMaxLines: 3,
                  ),
                  validator: (v) =>
                      v!.trim().isEmpty ? 'En az bir sıra yaz.' : null,
                ),
                const SizedBox(height: 16),
                if (_error != null) ...[
                  NoticeCard(
                    title: 'Kaydedilemedi',
                    text: _error!,
                    isError: true,
                  ),
                  const SizedBox(height: 10),
                ],
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Kaydediliyor…' : 'Kaydet'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
