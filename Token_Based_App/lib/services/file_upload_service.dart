// ============================================
// FILE: services/file_upload_service.dart
// ============================================

import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';
import 'api_service.dart';
import 'auth_service.dart';

class FileUploadService {
  // Upload single file
  static Future<String> uploadFile(
    File file, {
    String folder = 'uploads',
  }) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      final uri = Uri.parse('${ApiService.baseUrl}/upload');
      final request = http.MultipartRequest('POST', uri);

      request.headers['Authorization'] = 'Bearer $token';
      request.fields['folder'] = folder;

      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          file.path,
          filename: basename(file.path),
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = ApiService.handleResponse(response);
        return data['url'];
      } else {
        throw Exception('Upload failed');
      }
    } catch (e) {
      throw Exception('Failed to upload file: $e');
    }
  }

  // Upload multiple files
  static Future<List<String>> uploadMultipleFiles(
    List<File> files, {
    String folder = 'uploads',
  }) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      final uri = Uri.parse('${ApiService.baseUrl}/upload/multiple');
      final request = http.MultipartRequest('POST', uri);

      request.headers['Authorization'] = 'Bearer $token';
      request.fields['folder'] = folder;

      for (var file in files) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'files',
            file.path,
            filename: basename(file.path),
          ),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = ApiService.handleResponse(response);
        return List<String>.from(data['urls']);
      } else {
        throw Exception('Upload failed');
      }
    } catch (e) {
      throw Exception('Failed to upload files: $e');
    }
  }

  // Upload image with compression
  static Future<String> uploadImage(
    File imageFile, {
    String folder = 'images',
    int quality = 85,
  }) async {
    // Use ImageService to compress before uploading
    // final compressed = await ImageService.compressImage(imageFile, quality: quality);
    return await uploadFile(imageFile, folder: folder);
  }

  // Upload document
  static Future<String> uploadDocument(File document) async {
    return await uploadFile(document, folder: 'documents');
  }

  // Upload KYC document
  static Future<String> uploadKycDocument(File document) async {
    return await uploadFile(document, folder: 'kyc');
  }

  // Upload asset images
  static Future<List<String>> uploadAssetImages(List<File> images) async {
    return await uploadMultipleFiles(images, folder: 'assets');
  }

  // Delete file
  static Future<void> deleteFile(String fileUrl) async {
    await ApiService.delete('/upload?url=$fileUrl');
  }

  // Get file size
  static Future<int> getFileSize(File file) async {
    return await file.length();
  }

  // Validate file size (max 10MB)
  static Future<bool> validateFileSize(File file, {int maxSizeMB = 10}) async {
    final sizeInBytes = await getFileSize(file);
    final sizeInMB = sizeInBytes / (1024 * 1024);
    return sizeInMB <= maxSizeMB;
  }

  // Get file extension
  static String getFileExtension(File file) {
    return extension(file.path);
  }

  // Validate file type
  static bool isValidFileType(File file, List<String> allowedExtensions) {
    final ext = getFileExtension(file).toLowerCase();
    return allowedExtensions.contains(ext);
  }

  // Upload with progress callback
  static Future<String> uploadWithProgress(
    File file,
    Function(double progress) onProgress, {
    String folder = 'uploads',
  }) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      final uri = Uri.parse('${ApiService.baseUrl}/upload');
      final request = http.MultipartRequest('POST', uri);

      request.headers['Authorization'] = 'Bearer $token';
      request.fields['folder'] = folder;

      final fileSize = await file.length();
      final stream = file.openRead();
      int bytesUploaded = 0;

      final multipartFile = http.MultipartFile(
        'file',
        stream,
        fileSize,
        filename: basename(file.path),
      );

      request.files.add(multipartFile);

      final streamedResponse = await request.send();

      streamedResponse.stream.listen((chunk) {
        bytesUploaded += chunk.length;
        final progress = bytesUploaded / fileSize;
        onProgress(progress);
      }, onDone: () => onProgress(1.0));

      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = ApiService.handleResponse(response);
        return data['url'];
      } else {
        throw Exception('Upload failed');
      }
    } catch (e) {
      throw Exception('Failed to upload file: $e');
    }
  }
}
