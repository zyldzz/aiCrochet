import 'dart:io';

import 'package:flutter/material.dart';

import '../models/pattern.dart';
import '../services/api_service.dart';

class ResultPage extends StatefulWidget {
  const ResultPage({super.key, required this.imagePath});

  final String imagePath;

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  late final Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = analyzeImage(widget.imagePath);
  }

  String _rowText(PatternRow row) {
    final stitches = row.stitches.map((s) => '${s.count} ${s.type}').join(', ');
    final body = row.repeat > 1 ? '($stitches) x${row.repeat}' : stitches;
    final total = row.total != null ? ' [${row.total}]' : '';
    return 'Sıra ${row.no}: $body$total';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Analiz Sonucu')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 200,
            child: Image.file(File(widget.imagePath), fit: BoxFit.contain),
          ),
          const SizedBox(height: 16),
          FutureBuilder<Map<String, dynamic>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Card(
                  color: Colors.red.shade100,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      'Analiz yapılamadı. Sunucu açık mı? '
                      '(${snapshot.error})',
                    ),
                  ),
                );
              }

              final data = snapshot.data!;
              final pattern = CrochetPattern.fromJson(
                data['pattern'] as Map<String, dynamic>,
              );
              final isStub = data['stub'] == true;
              final errors = (data['errors'] as List).cast<String>();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (isStub)
                    Card(
                      color: Colors.amber.shade100,
                      child: const Padding(
                        padding: EdgeInsets.all(12),
                        child: Text(
                          'Model henüz bağlı değil. Bu, sunucudan gelen '
                          'örnek bir pattern; fotoğrafa göre üretilmedi.',
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Text(
                    'Pattern (${pattern.shape})',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Renk: ${pattern.colors.join(', ')}'
                    '${pattern.start != null ? '  •  Başlangıç: ${pattern.start}' : ''}',
                  ),
                  const SizedBox(height: 8),
                  for (final row in pattern.rows)
                    ListTile(title: Text(_rowText(row))),
                  if (errors.isNotEmpty)
                    Card(
                      color: Colors.red.shade100,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          'Kural motoru uyarıları:\n${errors.join('\n')}',
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
