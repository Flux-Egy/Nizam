/// A starting point for a diary entry: a few short prompts the user answers
/// under each line.
class DiaryTemplate {
  const DiaryTemplate({required this.title, required this.prompts});

  /// Suggested entry title, used when the title field is still empty.
  final String title;

  /// One prompt per block.
  final List<String> prompts;

  /// The text dropped into the body: each prompt on its own line followed
  /// by an empty line to write the answer in.
  String get body => [for (final p in prompts) '$p\n\n'].join().trimRight();
}
