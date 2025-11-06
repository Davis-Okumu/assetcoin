// ============================================
// FILE: services/image_service.dart
// ============================================

import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class ImageService {
  static final ImagePicker _picker = ImagePicker();

  // Pick image from gallery
  static Future<File?> pickImageFromGallery() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      return File(pickedFile.path);
    }
    return null;
  }

  // Pick image from camera
  static Future<File?> pickImageFromCamera() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      return File(pickedFile.path);
    }
    return null;
  }

  // Pick multiple images
  static Future<List<File>> pickMultipleImages({int limit = 5}) async {
    final List<XFile> pickedFiles = await _picker.pickMultiImage(
      imageQuality: 85,
    );

    if (pickedFiles.length > limit) {
      return pickedFiles.take(limit).map((xFile) => File(xFile.path)).toList();
    }

    return pickedFiles.map((xFile) => File(xFile.path)).toList();
  }

  // Compress image
  static Future<File> compressImage(File imageFile, {int quality = 85}) async {
    final bytes = await imageFile.readAsBytes();
    final image = img.decodeImage(bytes);

    if (image == null) return imageFile;

    // Resize if too large
    img.Image resized = image;
    if (image.width > 1920 || image.height > 1920) {
      resized = img.copyResize(
        image,
        width: image.width > image.height ? 1920 : null,
        height: image.height > image.width ? 1920 : null,
      );
    }

    // Compress
    final compressed = img.encodeJpg(resized, quality: quality);

    // Save compressed image
    final dir = await getTemporaryDirectory();
    final targetPath = path.join(
      dir.path,
      'compressed_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );

    final compressedFile = File(targetPath);
    await compressedFile.writeAsBytes(compressed);

    return compressedFile;
  }

  // Resize image
  static Future<File> resizeImage(
    File imageFile, {
    int width = 800,
    int height = 800,
  }) async {
    final bytes = await imageFile.readAsBytes();
    final image = img.decodeImage(bytes);

    if (image == null) return imageFile;

    final resized = img.copyResize(image, width: width, height: height);
    final resizedBytes = img.encodeJpg(resized);

    final dir = await getTemporaryDirectory();
    final targetPath = path.join(
      dir.path,
      'resized_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );

    final resizedFile = File(targetPath);
    await resizedFile.writeAsBytes(resizedBytes);

    return resizedFile;
  }

  // Create thumbnail
  static Future<File> createThumbnail(File imageFile, {int size = 200}) async {
    final bytes = await imageFile.readAsBytes();
    final image = img.decodeImage(bytes);

    if (image == null) return imageFile;

    final thumbnail = img.copyResize(image, width: size, height: size);
    final thumbnailBytes = img.encodeJpg(thumbnail, quality: 70);

    final dir = await getTemporaryDirectory();
    final targetPath = path.join(
      dir.path,
      'thumb_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );

    final thumbnailFile = File(targetPath);
    await thumbnailFile.writeAsBytes(thumbnailBytes);

    return thumbnailFile;
  }

  // Get image size in bytes
  static Future<int> getImageSize(File imageFile) async {
    return await imageFile.length();
  }

  // Validate image size (max 5MB)
  static Future<bool> validateImageSize(
    File imageFile, {
    int maxSizeMB = 5,
  }) async {
    final sizeInBytes = await getImageSize(imageFile);
    final sizeInMB = sizeInBytes / (1024 * 1024);
    return sizeInMB <= maxSizeMB;
  }

  // Delete temporary images
  static Future<void> cleanupTempImages() async {
    final dir = await getTemporaryDirectory();
    final files = dir.listSync();

    for (var file in files) {
      if (file is File &&
          (file.path.contains('compressed_') ||
              file.path.contains('resized_') ||
              file.path.contains('thumb_'))) {
        try {
          await file.delete();
        } catch (e) {
          // Ignore deletion errors
        }
      }
    }
  }
}
