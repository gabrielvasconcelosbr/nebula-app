int stableSeed(String text) {
  var hash = 17;

  for (final unit in text.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }

  return hash;
}
