import 'models/product.dart';

class ProductRecommendation {
  final String? servingTips;
  final List<Product> pairings;

  const ProductRecommendation({this.servingTips, this.pairings = const []});

  bool get isEmpty => (servingTips == null || servingTips!.isEmpty) && pairings.isEmpty;
}

ProductRecommendation buildRecommendation(Product product, List<Product> all) {
  final pairings = <Product>[];

  if (product.pairingIds.isNotEmpty) {
    final byId = {for (final p in all) p.id: p};
    for (final id in product.pairingIds) {
      final p = byId[id];
      if (p != null && p.id != product.id) pairings.add(p);
    }
  }

  final productKey = _matchKey(product.category);

  if (pairings.isEmpty && productKey != null) {
    final companionKeys = _categoryPairings[productKey] ?? const <String>[];
    for (final p in all) {
      if (p.id == product.id) continue;
      final key = _matchKey(p.category);
      if (key != null && companionKeys.contains(key)) {
        pairings.add(p);
        if (pairings.length >= 6) break;
      }
    }
  }

  if (pairings.isEmpty && product.category != null) {
    for (final p in all) {
      if (p.id == product.id) continue;
      if (p.category == null) continue;
      if (_normalize(p.category!) == _normalize(product.category!)) {
        pairings.add(p);
        if (pairings.length >= 6) break;
      }
    }
  }

  final tips = product.servingTips?.trim().isNotEmpty == true
      ? product.servingTips
      : (productKey != null ? _categoryTips[productKey] : null);

  return ProductRecommendation(servingTips: tips, pairings: pairings);
}

String _normalize(String s) =>
    s.toLowerCase().replaceAll(RegExp(r'[\s\-_/.,]+'), '');

String? _matchKey(String? category) {
  if (category == null || category.trim().isEmpty) return null;
  final norm = _normalize(category);
  if (_categoryPairings.containsKey(norm)) return norm;
  for (final key in _categoryPairings.keys) {
    if (norm.contains(key) || key.contains(norm)) return key;
  }
  return null;
}

const Map<String, String> _categoryTips = {
  'мясо':
      'Хранить при +2…+4 °C. Перед готовкой дать 30 минут полежать при комнатной температуре — мясо равномернее прожарится. Подавайте с печёными корнеплодами и красным вином.',
  'птица':
      'Идеально для томления и су-вид. Маринад с тимьяном и чесноком за 4–6 часов раскрывает вкус. Подавайте с белым вином и зелёным салатом.',
  'рыба':
      'Свежая рыба пахнет морем, не «рыбой». Хранить на льду до приготовления. Тонкие ломтики лимона и оливковое масло — лучший аккомпанемент.',
  'морепродукты':
      'Размораживать только в холодильнике, не в воде. Подавайте на льду с белым сухим вином или шампанским.',
  'овощи':
      'Корнеплоды любят прохладу и темноту, листовые — холодильник. Не мойте перед хранением — только перед готовкой.',
  'фрукты':
      'Косточковые и ягоды — на верхнюю полку холодильника. Цитрусы и яблоки можно держать в вазе при комнатной температуре до недели.',
  'ягоды':
      'Хрупкие — в один слой на бумажном полотенце. Мыть только перед подачей. Прекрасны с густыми сливками или мягким сыром.',
  'молочные':
      'Хранить в керамической или стеклянной посуде при +2…+6 °C. Сочетается с ягодами, мёдом, тёплым хлебом и трюфельной пастой.',
  'молочка':
      'Хранить в керамической или стеклянной посуде при +2…+6 °C. Сочетается с ягодами, мёдом и трюфельной пастой.',
  'сыры':
      'Достаньте из холодильника за 30–40 минут до подачи — раскроется аромат. Идеально с хрустящим багетом, грушей и красным сухим вином.',
  'хлеб':
      'Лучше всего съесть в день покупки. На 2-3 минуты в духовку 180 °C — вернёт хрустящую корку.',
  'напитки':
      'Подавать охлаждёнными до +6…+8 °C. Открытую бутылку вина — на 1–2 дня, при +12 °C, в стоячем положении.',
  'вино':
      'Красное — комнатной температуры (+16…+18 °C). Белое — +8…+10 °C. Бокал заполнять на треть.',
  'крупы':
      'Промывать до прозрачной воды. Соотношение 1:2 для риса, 1:3 для гречки. Дайте настояться под крышкой 5–10 минут после готовности.',
  'выпечка':
      'Лучше всего — в день покупки. Замораживать можно сразу — потом 4-5 минут в духовке 160 °C.',
  'десерты':
      'Подавать слегка охлаждёнными. Сочетаются с эспрессо или сладким десертным вином.',
  'специи':
      'Хранить в герметичной посуде, вдали от света и плиты. Молоть непосредственно перед использованием — аромат раскроется в разы ярче.',
  'масла':
      'Тёмное стекло, прохладное место. Оливковое extra virgin — для подачи и заправок, а не для жарки на сильном огне.',
  'бакалея':
      'Сухое и прохладное место в герметичной таре. Открытую упаковку — пересыпать в стекло, чтобы дольше сохранила свежесть.',
};

const Map<String, List<String>> _categoryPairings = {
  'мясо': ['овощи', 'специи', 'вино', 'напитки'],
  'птица': ['овощи', 'специи', 'вино'],
  'рыба': ['овощи', 'специи', 'вино'],
  'морепродукты': ['овощи', 'вино', 'специи'],
  'овощи': ['мясо', 'птица', 'рыба', 'масла'],
  'фрукты': ['молочные', 'молочка', 'сыры', 'выпечка'],
  'ягоды': ['молочные', 'молочка', 'десерты', 'выпечка'],
  'молочные': ['фрукты', 'ягоды', 'хлеб', 'выпечка'],
  'молочка': ['фрукты', 'ягоды', 'хлеб', 'выпечка'],
  'сыры': ['фрукты', 'хлеб', 'вино', 'выпечка'],
  'хлеб': ['сыры', 'молочные', 'молочка', 'мясо'],
  'напитки': ['десерты', 'выпечка', 'фрукты'],
  'вино': ['сыры', 'мясо', 'рыба'],
  'крупы': ['овощи', 'мясо', 'птица', 'специи'],
  'выпечка': ['напитки', 'фрукты', 'молочные'],
  'десерты': ['напитки', 'ягоды', 'фрукты'],
  'специи': ['мясо', 'птица', 'рыба', 'крупы'],
  'масла': ['овощи', 'хлеб', 'специи'],
  'бакалея': ['специи', 'масла', 'крупы'],
};
