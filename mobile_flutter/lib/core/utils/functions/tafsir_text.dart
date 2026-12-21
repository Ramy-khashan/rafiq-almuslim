/// A run of tafsir text; [bold] for what the source marks `<strong>`
/// (usually the quoted ayah or hadith).
class TafsirRun {
  const TafsirRun(this.text, {this.bold = false});

  final String text;
  final bool bold;

  @override
  bool operator ==(Object other) =>
      other is TafsirRun && other.text == text && other.bold == bold;

  @override
  int get hashCode => Object.hash(text, bold);

  @override
  String toString() => bold ? '**$text**' : text;
}

const _entities = {
  '&nbsp;': ' ',
  '&quot;': '"',
  '&#39;': "'",
  '&lt;': '<',
  '&gt;': '>',
  '&amp;': '&',
};

/// Turns Quranpedia's light HTML (`<br />`, `<p>`, `<strong>`, entities)
/// into plain runs, keeping paragraph breaks and bold passages.
List<TafsirRun> parseTafsirHtml(String html) {
  var s = html
      .replaceAll('\r', '')
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</p\s*>', caseSensitive: false), '\n');
  final runs = <TafsirRun>[];
  var bold = false;
  final tag = RegExp(r'<(/?)([a-zA-Z0-9]+)[^>]*>');
  var last = 0;
  void add(String text) {
    if (text.isEmpty) return;
    if (runs.isNotEmpty && runs.last.bold == bold) {
      runs[runs.length - 1] = TafsirRun(runs.last.text + text, bold: bold);
    } else {
      runs.add(TafsirRun(text, bold: bold));
    }
  }

  // Open tags that change the weight, so a nested close restores it.
  final stack = <(String, bool)>[];
  for (final m in tag.allMatches(s)) {
    add(_decode(s.substring(last, m.start)));
    final name = m.group(2)!.toLowerCase();
    final closing = m.group(1)!.isNotEmpty;
    // <strong>/<b>, and the quoted ayahs: <span class="book-ayah …">.
    final marks =
        name == 'strong' ||
        name == 'b' ||
        (name == 'span' && m.group(0)!.contains('book-ayah'));
    if (!closing && (marks || name == 'span')) {
      stack.add((name, bold));
      if (marks) bold = true;
    } else if (closing) {
      final i = stack.lastIndexWhere((e) => e.$1 == name);
      if (i >= 0) {
        bold = stack[i].$2;
        stack.removeRange(i, stack.length);
      }
    }
    last = m.end;
  }
  add(_decode(s.substring(last)));
  // Collapse blank lines and trim the ends.
  for (var i = 0; i < runs.length; i++) {
    runs[i] = TafsirRun(
      runs[i].text
          .replaceAll(RegExp(r'[ \t]+\n'), '\n')
          .replaceAll(RegExp(r'\n{3,}'), '\n\n'),
      bold: runs[i].bold,
    );
  }
  if (runs.isNotEmpty) {
    runs[0] = TafsirRun(runs[0].text.trimLeft(), bold: runs[0].bold);
    final l = runs.length - 1;
    runs[l] = TafsirRun(runs[l].text.trimRight(), bold: runs[l].bold);
  }
  return runs.where((r) => r.text.isNotEmpty).toList();
}

/// Plain text without any markup.
String tafsirPlainText(String html) =>
    parseTafsirHtml(html).map((r) => r.text).join();

String _decode(String s) {
  var out = s;
  _entities.forEach((k, v) => out = out.replaceAll(k, v));
  return out;
}
