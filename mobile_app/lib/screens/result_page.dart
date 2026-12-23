import 'dart:io';

import 'package:flutter/material.dart';

import '../models/pattern.dart';
import '../services/api_service.dart';
import '../services/library.dart';
import '../widgets/notice_card.dart';
import 'chart_page.dart';
import 'row_tracker_page.dart';

class ResultPage extends StatefulWidget {
  const ResultPage({super.key, required this.imagePath});

  final String imagePath;

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  late Future<Map<String, dynamic>> _future;
  bool _saving = false;
  CrochetPattern? _saved;

  @override
  void initState() {
    super.initState();
    _future = analyzeImage(widget.imagePath);
  }

  void _retry() {
    setState(() {
      _future = analyzeImage(widget.imagePath);
    });
  }

  Future<void> _save(Map<String, dynamic> analysis) async {
    setState(() {
      _saving = true;
    });
    String message;
    try {
      _saved = await savePattern(analysis, widget.imagePath);
      message = 'Kaydedilenler\'e eklendi.';
    } on HttpException catch (e) {
      message = 'Kaydedilemedi. ${e.message}';
    } catch (_) {
      message = 'Kaydedilemedi, tekrar deneyin.';
    }
    if (!mounted) return;
    setState(() {
      _saving = false;
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _openTracker(CrochetPattern pattern) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => RowTrackerPage(pattern: pattern)));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _future,
      builder: (context, snapshot) {
        final done = snapshot.connectionState == ConnectionState.done;
        final data = done && !snapshot.hasError ? snapshot.data : null;
        final pattern = data == null
            ? null
            : CrochetPattern.fromJson(data['pattern'] as Map<String, dynamic>);

        return Scaffold(
          appBar: AppBar(title: const Text('Analiz sonucu')),
          bottomNavigationBar:
              data == null || pattern == null || pattern.rows.isEmpty
              ? null
              : SafeArea(
                  minimum: const EdgeInsets.all(16),
                  child: _actionButton(data),
                ),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SizedBox(
                  height: 220,
                  child: Card(
                    margin: EdgeInsets.zero,
                    child: Image.file(
                      File(widget.imagePath),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (!done) ...[
                  const SizedBox(height: 24),
                  const Center(child: CircularProgressIndicator()),
                  const SizedBox(height: 16),
                  const Text(
                    'Fotoğraf inceleniyor, bu biraz sürebilir.',
                    textAlign: TextAlign.center,
                  ),
                ] else if (data == null) ...[
                  NoticeCard(
                    title: 'Analiz yapılamadı',
                    text: switch (snapshot.error) {
                      HttpException(:final message) => message,
                      _ => 'Sunucuya ulaşılamadı. Sunucu açık mı?',
                    },
                    isError: true,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: _retry,
                    child: const Text('Tekrar dene'),
                  ),
                ] else
                  ..._patternDetails(data, pattern!),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _actionButton(Map<String, dynamic> data) {
    final saved = _saved;
    if (saved != null) {
      return FilledButton.icon(
        onPressed: () => _openTracker(saved),
        icon: const Icon(Icons.checklist),
        label: const Text('Sıra takipçisinde aç'),
      );
    }
    return FilledButton.icon(
      onPressed: _saving ? null : () => _save(data),
      icon: const Icon(Icons.bookmark_add_outlined),
      label: const Text('Kaydet'),
    );
  }

  List<Widget> _patternDetails(
    Map<String, dynamic> data,
    CrochetPattern pattern,
  ) {
    final warnings = (data['errors'] as List).cast<String>();

    return [
      Text(
        pattern.title,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 4),
      Text('${pattern.rows.length} sıra'),
      const SizedBox(height: 8),
      if (data['stub'] == true)
        const NoticeCard(
          title: 'Örnek sonuç',
          text:
              'Model henüz bağlı değil. Bu pattern fotoğrafa göre '
              'üretilmedi.',
        ),
      if (warnings.isNotEmpty)
        NoticeCard(
          title: 'Kural motoru uyarıları',
          text: warnings.join('\n'),
          isError: true,
        ),
      if (pattern.rows.isNotEmpty)
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => ChartPage(pattern: _saved ?? pattern)),
          ),
          icon: const Icon(Icons.schema_outlined),
          label: const Text('Görsel şema'),
        ),
      Card(
        child: Column(
          children: [
            if (pattern.startText != null)
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: Text('Başlangıç: ${pattern.startText}'),
              ),
            for (final row in pattern.rows)
              ListTile(dense: true, title: Text(row.text)),
          ],
        ),
      ),
    ];
  }
}
