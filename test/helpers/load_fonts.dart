import 'dart:io';

import 'package:flutter/services.dart';

/// Loads the bundled Chango and ABeeZee files so widget tests measure text
/// with the real fonts (otherwise Flutter uses a very wide test font and
/// reports overflows that never happen on a phone).
Future<void> loadAppFonts() async {
  Future<ByteData> read(String path) async {
    final bytes = await File(path).readAsBytes();
    return ByteData.sublistView(Uint8List.fromList(bytes));
  }

  final chango = FontLoader('Chango')..addFont(read('assets/fonts/Chango-Regular.ttf'));
  final abeezee = FontLoader('ABeeZee')
    ..addFont(read('assets/fonts/ABeeZee-Regular.ttf'))
    ..addFont(read('assets/fonts/ABeeZee-Italic.ttf'));
  await chango.load();
  await abeezee.load();
}
