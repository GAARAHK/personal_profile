// lib/utils/file_saver_io.dart
import 'dart:io';
import 'dart:typed_data';
import 'package:file_selector/file_selector.dart';

Future<void> saveFile(String fileName, Uint8List bytes) async {
  final FileSaveLocation? result = await getSaveLocation(
    suggestedName: fileName,
    acceptedTypeGroups: [
      const XTypeGroup(label: 'Images', extensions: ['png']),
    ],
  );

  if (result != null) {
    final File file = File(result.path);
    await file.writeAsBytes(bytes);
  }
}
