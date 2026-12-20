class StitchGroup {
  const StitchGroup({required this.type, required this.count});

  final String type;
  final int count;

  factory StitchGroup.fromJson(Map<String, dynamic> json) {
    return StitchGroup(
      type: json['type'] as String,
      count: json['count'] as int,
    );
  }
}

class PatternRow {
  const PatternRow({
    required this.no,
    required this.stitches,
    this.repeat = 1,
    this.total,
  });

  final int no;
  final List<StitchGroup> stitches;
  final int repeat;
  final int? total;

  /// Sıra numarası ve toplam olmadan; örnek model formunda da böyle yazılır.
  String get body {
    final group = stitches.map((s) => '${s.count} ${s.type}').join(', ');
    return repeat > 1 ? '($group) x$repeat' : group;
  }

  String get text => 'Sıra $no: $body${total != null ? ' [$total]' : ''}';

  factory PatternRow.fromJson(Map<String, dynamic> json) {
    return PatternRow(
      no: json['no'] as int,
      stitches: (json['stitches'] as List)
          .map((s) => StitchGroup.fromJson(s as Map<String, dynamic>))
          .toList(),
      repeat: json['repeat'] as int? ?? 1,
      total: json['total'] as int?,
    );
  }
}

const shapeNames = {
  'circle': 'Daire',
  'square': 'Kare',
  'rectangle': 'Dikdörtgen',
  'other': 'Diğer',
};

const _colorNames = {
  'red': 'Kırmızı',
  'yellow': 'Sarı',
  'blue': 'Mavi',
  'light blue': 'Açık mavi',
  'green': 'Yeşil',
  'teal': 'Turkuaz',
  'pink': 'Pembe',
  'purple': 'Mor',
  'orange': 'Turuncu',
  'brown': 'Kahverengi',
  'white': 'Beyaz',
  'black': 'Siyah',
  'gray': 'Gri',
};

class CrochetPattern {
  const CrochetPattern({
    required this.shape,
    required this.colors,
    required this.rows,
    this.start,
    this.id,
    this.name,
    this.photoAsset,
    this.photoUrl,
    this.warnings = const [],
    this.isStub = false,
  });

  final String shape;
  final List<String> colors;
  final List<PatternRow> rows;
  final String? start;
  // İlerlemenin hangi modele ait olduğunu belirler (örnek modellerde parça adı).
  final String? id;
  // Adminin verdiği ad; yoksa başlık şekil ve renkten oluşur.
  final String? name;
  final String? photoAsset;
  final String? photoUrl;
  // Kaydedilen analizlerde kural motorunun uyarıları.
  final List<String> warnings;
  // Model bağlı değilken gelen, fotoğrafa göre üretilmemiş sonuç.
  final bool isStub;

  String get title {
    if (name != null) return name!;
    final shapeName = shapeNames[shape] ?? shape;
    if (colors.isEmpty) return shapeName;
    return '$shapeName - ${colors.map((c) => _colorNames[c] ?? c).join(', ')}';
  }

  String? get startText => switch (start) {
    'magic_ring' => 'Sihirli halka (magic ring)',
    'foundation_chain' => 'Başlangıç zinciri (foundation chain)',
    _ => start,
  };

  factory CrochetPattern.fromJson(
    Map<String, dynamic> json, {
    String? id,
    String? name,
    String? photoAsset,
    String? photoUrl,
    List<String> warnings = const [],
    bool isStub = false,
  }) {
    return CrochetPattern(
      shape: json['shape'] as String,
      colors: (json['colors'] as List).map((c) => c as String).toList(),
      rows: (json['rows'] as List)
          .map((r) => PatternRow.fromJson(r as Map<String, dynamic>))
          .toList(),
      start: json['start'] as String?,
      id: id,
      name: name,
      photoAsset: photoAsset,
      photoUrl: photoUrl,
      warnings: warnings,
      isStub: isStub,
    );
  }
}
