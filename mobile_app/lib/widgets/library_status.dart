import 'dart:io';

import 'package:flutter/material.dart';

import '../services/library.dart';
import 'notice_card.dart';

/// Hesaptaki kayıtlar okunana kadar gösterilir: yükleniyor veya hata.
class LibraryStatus extends StatelessWidget {
  const LibraryStatus({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: libraryError,
      builder: (context, error, _) {
        if (error == null) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NoticeCard(
                title: 'Kayıtların yüklenemedi',
                text: error,
                isError: true,
              ),
              const SizedBox(height: 8),
              const OutlinedButton(
                onPressed: loadLibrary,
                child: Text('Tekrar dene'),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// [action] sunucuda başarısız olursa nedenini ekranın altında gösterir.
Future<void> runOrNotify(
  BuildContext context,
  Future<void> Function() action,
) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
  } on HttpException catch (e) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(e.message)));
  }
}
