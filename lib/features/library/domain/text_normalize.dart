const _articles = ['the ', 'a ', 'an '];

const _foldMap = {
  'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a', //
  'ç': 'c', 'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', //
  'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i', 'ñ': 'n', //
  'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', 'ø': 'o', //
  'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', 'ý': 'y', 'ÿ': 'y', 'ß': 'ss',
};

/// Lower-cases and strips common Latin diacritics so "Beyoncé" matches
/// "beyonce".
String fold(String input) {
  final lower = input.toLowerCase();
  final buffer = StringBuffer();
  for (final rune in lower.runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_foldMap[char] ?? char);
  }
  return buffer.toString();
}

/// Key used for alphabetical ordering: folded, trimmed, leading article
/// ("The", "A", "An") ignored.
String sortKey(String input) {
  final folded = fold(input.trim());
  for (final article in _articles) {
    if (folded.startsWith(article) && folded.length > article.length) {
      return folded.substring(article.length);
    }
  }
  return folded;
}
