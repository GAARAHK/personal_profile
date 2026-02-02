// lib/utils/file_saver_web.dart
import 'dart:typed_data';
import 'package:universal_html/html.dart' as html;

Future<void> saveFile(String fileName, Uint8List bytes) async {
  final blob = html.Blob([bytes]);
  final url = html.Url.createObjectUrlFromBlob(blob);
  
  final anchor = html.AnchorElement(href: url)
    ..setAttribute("download", fileName)
    ..click();
    
  html.Url.revokeObjectUrl(url);
}
