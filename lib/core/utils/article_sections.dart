typedef ArticleSection = ({String title, String body});

/// Splits a markdown article at its "## " headings, for the contents list.
/// Bare "##" and "---" lines were only used as spacing and are dropped.
/// A leading "# " title is dropped too: the page already shows the title.
/// Code blocks are left exactly as written.
List<ArticleSection> splitArticle(String markdown) {
  final sections = <ArticleSection>[];
  var title = '';
  final body = <String>[];
  var inCode = false;

  void close() {
    final text = body.join('\n').trim();
    if (title.isNotEmpty || text.isNotEmpty) {
      sections.add((title: title, body: text));
    }
    body.clear();
  }

  for (final line in markdown.split('\n')) {
    final clean = line.trim();
    if (clean.startsWith('```')) inCode = !inCode;
    if (!inCode && line.startsWith('## ')) {
      close();
      title = clean.substring(3).trim();
    } else if (!inCode &&
        sections.isEmpty &&
        title.isEmpty &&
        clean.startsWith('# ')) {
      continue;
    } else if (inCode || (clean != '##' && clean != '---')) {
      body.add(line);
    }
  }
  close();
  return sections;
}
