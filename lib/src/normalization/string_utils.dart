/// Tira de [text] os caracteres de [chars] das duas pontas (o `trim(vararg chars)` do Kotlin).
String trimChars(String text, Set<String> chars) {
  var start = 0;
  var end = text.length;
  while (start < end && chars.contains(text[start])) {
    start++;
  }
  while (end > start && chars.contains(text[end - 1])) {
    end--;
  }
  return text.substring(start, end);
}

/// Tira de [text] os caracteres de [chars] só do fim (o `trimEnd(vararg chars)` do Kotlin).
String trimEndChars(String text, Set<String> chars) {
  var end = text.length;
  while (end > 0 && chars.contains(text[end - 1])) {
    end--;
  }
  return text.substring(0, end);
}
