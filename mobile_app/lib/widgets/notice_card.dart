import 'package:flutter/material.dart';

/// Simgeli uyarı kutusu. [isError] kırmızı, değilse sarı gösterir.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.title,
    required this.text,
    this.isError = false,
  });

  final String title;
  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: isError ? Colors.red.shade50 : Colors.amber.shade50,
      child: ListTile(
        leading: Icon(
          isError ? Icons.error_outline : Icons.info_outline,
          color: isError ? Colors.red.shade800 : Colors.amber.shade900,
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(text),
      ),
    );
  }
}
