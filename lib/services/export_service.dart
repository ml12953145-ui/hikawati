import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ExportService {
  Future<File?> makeGif(List<Uint8List> frames, String title) async {
    if (frames.isEmpty) return null;

    final encoder = img.GifEncoder();
    for (final bytes in frames) {
      final decoded = img.decodePng(bytes);
      if (decoded == null) continue;
      final resized = img.copyResize(decoded, width: 480);
      encoder.addFrame(resized, duration: 12);
    }

    final gif = encoder.finish();
    if (gif == null) return null;

    final dir = await getApplicationDocumentsDirectory();
    final safe = title.replaceAll(RegExp(r'[^\w\u0600-\u06FF]+'), '_');
    final file = File('${dir.path}/hikawati_$safe.gif');
    await file.writeAsBytes(gif);
    return file;
  }

  Future<void> share(File file, String title) async {
    await Share.shareXFiles(
      [XFile(file.path)],
      text: '$title - اتعملت بحكواتي',
    );
  }
}
