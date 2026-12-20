import 'package:flutter/material.dart';

import '../models/pattern.dart';
import '../services/library.dart';
import '../widgets/library_status.dart';
import '../widgets/pattern_card.dart';
import 'sample_form_page.dart';

/// Örnek modelleri ekleme, düzenleme ve silme. Yalnızca admin profilinden
/// açılır. Uygulamayla gelen örnekler burada görünmez.
class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  void _openForm(BuildContext context, [CrochetPattern? sample]) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => SampleFormPage(sample: sample)));
  }

  Future<void> _confirmDelete(
    BuildContext context,
    CrochetPattern sample,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Örnek model silinsin mi?'),
        content: Text(
          '"${sample.title}" ve kullanıcıların bu modeldeki sıra '
          'ilerlemesi herkes için silinecek.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await runOrNotify(context, () => deleteSample(sample.id!));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Örnek modeller')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Yeni örnek model'),
      ),
      body: SafeArea(
        top: false,
        child: ValueListenableBuilder(
          valueListenable: library,
          builder: (context, value, _) {
            final samples = value?.samples ?? const [];
            if (samples.isEmpty) {
              return const Center(child: Text('Henüz eklediğin model yok'));
            }
            return ListView(
              // Alttaki boşluk, son kart düğmenin altında kalmasın diye.
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 88),
              children: [
                for (final sample in samples)
                  Card(
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox.square(
                          dimension: 48,
                          child: PatternPhoto(pattern: sample),
                        ),
                      ),
                      title: Text(
                        sample.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text('${sample.rows.length} sıra'),
                      trailing: IconButton(
                        tooltip: 'Sil',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _confirmDelete(context, sample),
                      ),
                      onTap: () => _openForm(context, sample),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
