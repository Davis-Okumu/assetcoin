import 'dart:io';
import 'package:image/image.dart' as img;

class ImageHelper {
  static Future<File> compressImage(File file, {int quality = 80}) async {
    final image = img.decodeImage(file.readAsBytesSync());
    final compressed = img.encodeJpg(image!, quality: quality);
    return File(file.path)..writeAsBytesSync(compressed);
  }
}
