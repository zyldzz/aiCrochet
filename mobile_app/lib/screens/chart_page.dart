import 'package:flutter/material.dart';

import '../models/pattern.dart';
import '../models/stitches.dart';
import '../services/library.dart';
import '../widgets/library_status.dart';
import '../widgets/stitch_animation.dart';
import '../widgets/stitch_chart.dart';

/// Pattern'i sembollerle, sıra sıra ve düz cümlelerle gösterir.
class ChartPage extends StatefulWidget {
  const ChartPage({super.key, required this.pattern, this.initialRow = 0});

  final CrochetPattern pattern;
  final int initialRow;

  @override
  State<ChartPage> createState() => _ChartPageState();
}

class _ChartPageState extends State<ChartPage> {
  late int _row = widget.initialRow.clamp(0, widget.pattern.rows.length - 1);

  @override
  Widget build(BuildContext context) {
    final pattern = widget.pattern;
    final landscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final parts = [
      Expanded(
        flex: landscape ? 1 : 5,
        child: Card(
          margin: const EdgeInsets.all(12),
          child: canDrawChart(pattern)
              ? InteractiveViewer(
                  maxScale: 6,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: StitchChart(pattern: pattern, current: _row),
                  ),
                )
              : const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Bu pattern şema olarak çizilemeyecek kadar büyük ya da '
                      'eksik.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
        ),
      ),
      Expanded(flex: landscape ? 1 : 4, child: _details()),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Görsel şema')),
      body: SafeArea(
        top: false,
        child: Flex(
          direction: landscape ? Axis.horizontal : Axis.vertical,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: parts,
        ),
      ),
    );
  }

  /// Tamamlanan sıra sayısını kaydeder; kayıt olursa [thenShow] sırasına geçer.
  Future<void> _setDone(int value, {required int thenShow}) =>
      runOrNotify(context, () async {
        await saveProgress(widget.pattern.id!, value);
        if (mounted) setState(() => _row = thenShow);
      });

  /// Sıra takipçisiyle aynı kural: yalnızca sıradaki işaretlenir, yalnızca son
  /// işaretlenen geri alınır.
  Widget _progressButton(int done) {
    final rows = widget.pattern.rows;
    if (_row == done) {
      return FilledButton.icon(
        onPressed: () => _setDone(
          done + 1,
          thenShow: done + 1 < rows.length ? done + 1 : done,
        ),
        icon: const Icon(Icons.check),
        label: const Text('Bu sırayı yaptım'),
      );
    }
    if (_row > done) {
      return OutlinedButton(
        onPressed: () => setState(() => _row = done),
        child: Text('Önce sıra ${rows[done].no} bitmeli, oraya git'),
      );
    }
    return Row(
      children: [
        Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            done == rows.length && _row == done - 1
                ? 'Bütün sıralar tamamlandı!'
                : 'Bu sırayı yaptın',
          ),
        ),
        if (_row == done - 1)
          TextButton(
            onPressed: () => _setDone(done - 1, thenShow: done - 1),
            child: const Text('Geri al'),
          ),
      ],
    );
  }

  Widget _details() {
    final rows = widget.pattern.rows;
    final row = rows[_row];
    final bold = Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontWeight: FontWeight.w700);
    final base = baseStitch(widget.pattern, _row) ?? 'sc';
    final types = {for (final s in row.stitches) s.type};

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              tooltip: 'Önceki sıra',
              onPressed: _row == 0 ? null : () => setState(() => _row--),
            ),
            Expanded(
              child: Text(
                'Sıra ${row.no} / ${rows.length}',
                textAlign: TextAlign.center,
                style: bold,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              tooltip: 'Sonraki sıra',
              onPressed: _row == rows.length - 1
                  ? null
                  : () => setState(() => _row++),
            ),
          ],
        ),
        if (_row == 0)
          Text(
            isRoundChart(widget.pattern)
                ? 'Şema ortadan dışa doğru okunur, her halka bir sıradır.'
                : 'Şema alttan üste doğru okunur. Her sıra, numarasının '
                      'olduğu taraftan başlar.',
          ),
        if (_row == 0 && widget.pattern.startText != null)
          Text('Başlangıç: ${widget.pattern.startText}'),
        Text(describeRow(widget.pattern, _row)),
        // Kaydedilmemiş analizde ilerlemenin yazılacağı bir model yok.
        if (widget.pattern.id case final id?)
          ValueListenableBuilder(
            valueListenable: library,
            builder: (context, value, _) => value == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: _progressButton(
                      (value.progress[id] ?? 0).clamp(0, rows.length),
                    ),
                  ),
          ),
        const SizedBox(height: 16),
        Text('Bu sıradaki semboller', style: bold),
        const Text('Açıklamasını görmek için dokun.'),
        for (final type in types)
          if (stitchInfos[type] case final info?)
            ExpansionTile(
              key: PageStorageKey(type),
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 12),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              shape: const Border(),
              leading: StitchSymbol(type: type),
              title: Text('${info.name} ($type)'),
              children: [
                Text(info.howTo),
                const SizedBox(height: 12),
                // Başka sıraya geçince kapanır.
                StitchHowTo(
                  key: ValueKey('$_row $type $base'),
                  type: type,
                  base: base,
                ),
              ],
            ),
      ],
    );
  }
}
