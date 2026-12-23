enum StitchAction {
  /// İpi tığa dola: tığda 1 ilmek artar.
  yarnOver,

  /// Tığı ilmeğe batır.
  insert,

  /// İpi dola, batırılan ilmekten çek: tığda 1 ilmek artar.
  pullUp,

  /// İpi dola, tığdaki [StitchStep.count] ilmekten geçir: yerlerine 1 kalır.
  pullThrough,
}

class StitchStep {
  const StitchStep(
    this.action,
    this.text, {
    required this.loops,
    this.count = 0,
    this.target = 0,
  });

  final StitchAction action;
  final String text;
  // Adım bitince tığda kalan ilmek sayısı.
  final int loops;
  final int count;
  // Batırılan ilmek: 0 sıradaki, 1 onun yanındaki.
  final int target;

  /// Tığda tek ilmek kaldıysa ilmek tamamlanmıştır.
  bool get finishes => action == StitchAction.pullThrough && loops == 1;
}

/// İlmeğin adım adım yapılışı. Artış ve azaltma [base] ilmeğiyle yapılır.
List<StitchStep> stitchSteps(String type, {String base = 'sc'}) {
  final steps = <StitchStep>[];
  var loops = 1;

  void add(StitchAction action, String text, {int count = 0, int target = 0}) {
    loops += switch (action) {
      StitchAction.yarnOver || StitchAction.pullUp => 1,
      StitchAction.insert => 0,
      StitchAction.pullThrough => 1 - count,
    };
    steps.add(
      StitchStep(action, text, loops: loops, count: count, target: target),
    );
  }

  void through(int count, [String end = '']) => add(
    StitchAction.pullThrough,
    'İpi dola, tığdaki $count ilmeğin içinden geçir.$end',
    count: count,
  );

  // İlmeğin son geçirmesinden önceki kısmı.
  void begin(
    String type, {
    int target = 0,
    String into = "Tığı yeşil V'nin altından, önden arkaya batır.",
  }) {
    final wraps = switch (type) {
      'hdc' || 'dc' => 1,
      'tr' => 2,
      _ => 0,
    };
    for (var i = 0; i < wraps; i++) {
      add(
        StitchAction.yarnOver,
        i == 0 ? 'İpi tığa dola.' : 'İpi bir kez daha tığa dola.',
      );
    }
    add(StitchAction.insert, into, target: target);
    add(
      StitchAction.pullUp,
      'Arkada ipi dola ve ilmeğin içinden öne çek.',
      target: target,
    );
    if (type == 'dc') through(2);
    if (type == 'tr') {
      through(2);
      through(2);
    }
  }

  switch (type) {
    case 'ch':
      through(1, ' 1 zincir oldu.');
      through(1, ' 2 zincir oldu.');
    case 'inc':
      begin(base);
      through(loops, ' İlk ilmek tamam.');
      begin(base, into: 'Tığı yine aynı ilmeğe, önden arkaya batır.');
      through(loops, ' Aynı yerde 2 ilmek oldu.');
    case 'dec':
      begin(base);
      begin(base, target: 1, into: 'Tığı yandaki ilmeğe, önden arkaya batır.');
      through(loops, ' 2 ilmek birleşip 1 ilmek oldu.');
    default:
      begin(type);
      through(loops, ' İlmek tamam.');
  }
  return steps;
}
