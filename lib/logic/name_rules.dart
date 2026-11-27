/// Rules for decision titles, option names and criterion names.
abstract final class NameRules {
  static final RegExp _spaces = RegExp(r'\s+');

  /// The name as it should be saved and shown: trimmed, with runs of spaces
  /// collapsed to one ("  Budget   pick " → "Budget pick").
  static String clean(String raw) => raw.trim().replaceAll(_spaces, ' ');

  /// The key used to spot duplicates: cleaned and case-insensitive, so
  /// "Budget pick", "budget pick" and " BUDGET  PICK" all count as the same.
  static String duplicateKey(String raw) => clean(raw).toLowerCase();

  static bool isBlank(String raw) => clean(raw).isEmpty;

  /// Length after cleaning, so leading and trailing spaces don't count.
  static int length(String raw) => clean(raw).length;
}
