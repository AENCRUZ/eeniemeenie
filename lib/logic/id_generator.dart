/// Creates short unique ids for decisions, options and criteria.
///
/// Ids only need to be unique on this one device, so a timestamp plus a
/// counter is enough. No package or network service is needed.
class IdGenerator {
  IdGenerator._();

  static int _counter = 0;

  /// Returns an id such as `"lx3k2a9f-1b"`.
  static String next() {
    _counter = (_counter + 1) % 1296; // 36 * 36, keeps the suffix two characters long
    final time = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final suffix = _counter.toRadixString(36).padLeft(2, '0');
    return '$time-$suffix';
  }
}
