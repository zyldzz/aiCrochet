import 'package:flutter/material.dart';

import '../models/pattern.dart';
import '../services/library.dart';
import '../widgets/library_status.dart';
import '../widgets/notice_card.dart';
import 'chart_page.dart';

class RowTrackerPage extends StatefulWidget {
  const RowTrackerPage({super.key, required this.pattern});

  final CrochetPattern pattern;

  @override
  State<RowTrackerPage> createState() => _RowTrackerPageState();
}

class _RowTrackerPageState extends State<RowTrackerPage> {
  @override
  void initState() {
    super.initState();
    if (library.value == null) loadLibrary();
  }

  Future<void> _setDone(int value) =>
      runOrNotify(context, () => saveProgress(widget.pattern.id!, value));

  Future<void> _confirmReset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Takip sıfırlansın mı?'),
        content: const Text('Tüm işaretler kaldırılacak.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sıfırla'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) await _setDone(0);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: library,
      builder: (context, value, _) => _page(value),
    );
  }

  Widget _page(Library? library) {
    final rows = widget.pattern.rows;
    final loaded = library != null;
    // Sıralar sırayla örüldüğü için tamamlanan sıra sayısını tutmak yeterli.
    final done = (library?.progress[widget.pattern.id] ?? 0).clamp(
      0,
      rows.length,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sıra takipçisi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.undo),
            tooltip: 'Son sırayı geri al',
            onPressed: done == 0 ? null : () => _setDone(done - 1),
          ),
          IconButton(
            icon: const Icon(Icons.restart_alt),
            tooltip: 'Takibi sıfırla',
            onPressed: done == 0 ? null : _confirmReset,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.pattern.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    done == rows.length
                        ? '$done / ${rows.length} sıra - tamamlandı!'
                        : '$done / ${rows.length} sıra tamamlandı',
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: rows.isEmpty ? 0 : done / rows.length,
                    minHeight: 8,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  // Kayıtlar okunamasa da pattern okunabilsin.
                  if (!loaded)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: LibraryStatus(),
                    ),
                  if (widget.pattern.isStub)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: NoticeCard(
                        title: 'Örnek sonuç',
                        text: 'Bu pattern fotoğrafa göre üretilmedi.',
                      ),
                    ),
                  if (widget.pattern.warnings.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: NoticeCard(
                        title: 'Kural motoru uyarıları',
                        text: widget.pattern.warnings.join('\n'),
                        isError: true,
                      ),
                    ),
                  if (rows.isNotEmpty)
                    ListTile(
                      leading: const SizedBox(
                        width: 40,
                        child: Icon(Icons.schema_outlined),
                      ),
                      title: const Text('Görsel şema'),
                      subtitle: const Text('Sembolleri ve yapılışı gör'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ChartPage(
                            pattern: widget.pattern,
                            initialRow: done,
                          ),
                        ),
                      ),
                    ),
                  if (widget.pattern.startText != null)
                    ListTile(
                      // Kutucuklarla aynı genişlik, yazılar hizalı dursun.
                      leading: const SizedBox(
                        width: 40,
                        child: Icon(Icons.flag_outlined),
                      ),
                      title: Text('Başlangıç: ${widget.pattern.startText}'),
                    ),
                  for (var i = 0; i < rows.length; i++)
                    CheckboxListTile(
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(rows[i].text),
                      value: i < done,
                      selected: loaded && i == done,
                      activeColor: Theme.of(context).colorScheme.primary,
                      // Yalnızca sıradaki satır işaretlenir, yalnızca son
                      // işaretlenen satır geri alınır.
                      onChanged: loaded && (i == done || i == done - 1)
                          ? (checked) => _setDone(checked! ? i + 1 : i)
                          : null,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
