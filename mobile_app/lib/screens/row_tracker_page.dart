import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/pattern.dart';
import '../widgets/notice_card.dart';

class RowTrackerPage extends StatefulWidget {
  const RowTrackerPage({super.key, required this.pattern});

  final CrochetPattern pattern;

  @override
  State<RowTrackerPage> createState() => _RowTrackerPageState();
}

class _RowTrackerPageState extends State<RowTrackerPage> {
  // Sıralar sırayla örüldüğü için tamamlanan sıra sayısını tutmak yeterli.
  // null: kayıtlı ilerleme henüz okunmadı.
  int? _done;

  String get _key => 'progress_${widget.pattern.id}';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getInt(_key) ?? 0;
    if (!mounted) return;
    setState(() {
      _done = saved.clamp(0, widget.pattern.rows.length);
    });
  }

  Future<void> _setDone(int value) async {
    setState(() {
      _done = value;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, value);
  }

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
    final rows = widget.pattern.rows;
    final done = _done;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sıra takipçisi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.undo),
            tooltip: 'Son sırayı geri al',
            onPressed: done == null || done == 0
                ? null
                : () => _setDone(done - 1),
          ),
          IconButton(
            icon: const Icon(Icons.restart_alt),
            tooltip: 'Takibi sıfırla',
            onPressed: done == null || done == 0 ? null : _confirmReset,
          ),
        ],
      ),
      body: done == null
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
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
                        if (widget.pattern.startText != null)
                          ListTile(
                            // Kutucuklarla aynı genişlik, yazılar hizalı dursun.
                            leading: const SizedBox(
                              width: 40,
                              child: Icon(Icons.flag_outlined),
                            ),
                            title: Text(
                              'Başlangıç: ${widget.pattern.startText}',
                            ),
                          ),
                        for (var i = 0; i < rows.length; i++)
                          CheckboxListTile(
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text(rows[i].text),
                            value: i < done,
                            selected: i == done,
                            activeColor: Theme.of(context).colorScheme.primary,
                            // Yalnızca sıradaki satır işaretlenir, yalnızca son
                            // işaretlenen satır geri alınır.
                            onChanged: i == done || i == done - 1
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
