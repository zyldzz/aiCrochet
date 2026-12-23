import 'pattern.dart';

class StitchInfo {
  const StitchInfo(this.name, this.howTo, {this.produces = 1});

  final String name;
  final String howTo;
  // Bu sıraya kaç ilmek ekler (docs/stitches.md, "Üretir").
  final int produces;
}

const stitchInfos = {
  'ch': StitchInfo('zincir', 'İpi tığa dola, tığdaki ilmeğin içinden geçir.'),
  'sc': StitchInfo(
    'tek tığ',
    'Tığı ilmeğe batır, ipi dolayıp çek (tığda 2 ilmek olur). İpi tekrar '
        'dola, ikisinin içinden birden geçir.',
  ),
  'hdc': StitchInfo(
    'yarım direk',
    'Önce ipi tığa dola. Tığı ilmeğe batır, ipi dolayıp çek (tığda 3 ilmek '
        'olur). İpi tekrar dola, üçünün içinden birden geçir.',
  ),
  'dc': StitchInfo(
    'direk',
    'Önce ipi tığa dola. Tığı ilmeğe batır, ipi dolayıp çek (tığda 3 ilmek '
        'olur). İpi dolayıp 2 ilmekten geçir, bunu bir kez daha yap.',
  ),
  'tr': StitchInfo(
    'çift dolamalı direk',
    'Önce ipi tığa 2 kez dola. Tığı ilmeğe batır, ipi dolayıp çek (tığda 4 '
        'ilmek olur). İpi dolayıp 2 ilmekten geçir, bunu iki kez daha yap.',
  ),
  'inc': StitchInfo(
    'artış',
    'Aynı ilmeğin içine 2 ilmek ör. Böylece ilmek sayısı 1 artar.',
    produces: 2,
  ),
  'dec': StitchInfo(
    'azaltma',
    'Yan yana 2 ilmeği birlikte örüp tek ilmek yap. Böylece ilmek sayısı 1 '
        'azalır.',
  ),
};

/// Artış ve azaltmanın hangi ilmekle yapılacağı pattern'de yazmaz; parçada en
/// son kullanılan normal ilmekle yapılır.
String? baseStitch(CrochetPattern pattern, int index) => pattern.rows
    .take(index + 1)
    .expand((r) => r.stitches)
    .where((s) => !const {'ch', 'inc', 'dec'}.contains(s.type))
    .lastOrNull
    ?.type;

/// Sırayı yeni başlayan birinin anlayacağı cümlelerle anlatır.
String describeRow(CrochetPattern pattern, int index) {
  final row = pattern.rows[index];
  final steps = row.stitches
      .map((s) => '${s.count} ${stitchInfos[s.type]?.name ?? s.type}')
      .join(', ardından ');
  final lines = [
    row.repeat > 1
        ? 'Şunu ${row.repeat} kez tekrarla: $steps.'
        : 'Sırayla yap: $steps.',
  ];

  final base = baseStitch(pattern, index);
  if (base != null && row.stitches.any((s) => s.type == 'inc')) {
    final name = stitchInfos[base]?.name ?? base;
    lines.add('Artış için aynı ilmeğe 2 $name yap.');
  }
  if (row.total != null) {
    lines.add('Sıra bitince ${row.total} ilmeğin olmalı.');
  }
  return lines.join('\n');
}
