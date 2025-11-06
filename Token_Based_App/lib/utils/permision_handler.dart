// lib/utils/permission_handler.dart
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';

class AppPermissionHandler {
  // Request camera permission
  static Future<bool> requestCameraPermission(BuildContext context) async {
    final status = await Permission.camera.status;

    if (status.isGranted) {
      return true;
    }

    if (status.isDenied) {
      final result = await Permission.camera.request();
      if (result.isGranted) {
        return true;
      } else if (result.isPermanentlyDenied) {
        _showPermissionDialog(
          context,
          'Camera Permission Required',
          'Please enable camera permission in settings to take photos of your assets.',
        );
        return false;
      }
    }

    if (status.isPermanentlyDenied) {
      _showPermissionDialog(
        context,
        'Camera Permission Required',
        'Please enable camera permission in settings to take photos of your assets.',
      );
      return false;
    }

    return false;
  }

  // Request storage/photos permission
  static Future<bool> requestStoragePermission(BuildContext context) async {
    PermissionStatus status;

    // Android 13+ uses granular media permissions
    if (await _isAndroid13OrHigher()) {
      status = await Permission.photos.status;

      if (status.isGranted) {
        return true;
      }

      if (status.isDenied) {
        final result = await Permission.photos.request();
        if (result.isGranted) {
          return true;
        } else if (result.isPermanentlyDenied) {
          _showPermissionDialog(
            context,
            'Photos Permission Required',
            'Please enable photos permission in settings to upload asset images.',
          );
          return false;
        }
      }

      if (status.isPermanentlyDenied) {
        _showPermissionDialog(
          context,
          'Photos Permission Required',
          'Please enable photos permission in settings to upload asset images.',
        );
        return false;
      }
    } else {
      // Android 12 and below
      status = await Permission.storage.status;

      if (status.isGranted) {
        return true;
      }

      if (status.isDenied) {
        final result = await Permission.storage.request();
        if (result.isGranted) {
          return true;
        } else if (result.isPermanentlyDenied) {
          _showPermissionDialog(
            context,
            'Storage Permission Required',
            'Please enable storage permission in settings to upload files.',
          );
          return false;
        }
      }

      if (status.isPermanentlyDenied) {
        _showPermissionDialog(
          context,
          'Storage Permission Required',
          'Please enable storage permission in settings to upload files.',
        );
        return false;
      }
    }

    return false;
  }

  // Request notification permission
  static Future<bool> requestNotificationPermission(
    BuildContext context,
  ) async {
    final status = await Permission.notification.status;

    if (status.isGranted) {
      return true;
    }

    if (status.isDenied) {
      final result = await Permission.notification.request();
      if (result.isGranted) {
        return true;
      } else if (result.isPermanentlyDenied) {
        _showPermissionDialog(
          context,
          'Notification Permission Required',
          'Please enable notification permission in settings to receive important updates.',
        );
        return false;
      }
    }

    if (status.isPermanentlyDenied) {
      _showPermissionDialog(
        context,
        'Notification Permission Required',
        'Please enable notification permission in settings to receive important updates.',
      );
      return false;
    }

    return false;
  }

  // Request SMS permission (for OTP auto-read)
  static Future<bool> requestSmsPermission(BuildContext context) async {
    final status = await Permission.sms.status;

    if (status.isGranted) {
      return true;
    }

    if (status.isDenied) {
      final result = await Permission.sms.request();
      if (result.isGranted) {
        return true;
      } else if (result.isPermanentlyDenied) {
        _showPermissionDialog(
          context,
          'SMS Permission Required',
          'Please enable SMS permission in settings to auto-read verification codes.',
        );
        return false;
      }
    }

    if (status.isPermanentlyDenied) {
      _showPermissionDialog(
        context,
        'SMS Permission Required',
        'Please enable SMS permission in settings to auto-read verification codes.',
      );
      return false;
    }

    return false;
  }

  // Request multiple permissions at once
  static Future<Map<Permission, PermissionStatus>> requestMultiplePermissions(
    BuildContext context,
    List<Permission> permissions,
  ) async {
    final statuses = await permissions.request();

    // Check if any are permanently denied
    final permanentlyDenied = statuses.entries
        .where((entry) => entry.value.isPermanentlyDenied)
        .map((entry) => entry.key)
        .toList();

    if (permanentlyDenied.isNotEmpty) {
      _showPermissionDialog(
        context,
        'Permissions Required',
        'Some permissions are required for the app to function properly. Please enable them in settings.',
      );
    }

    return statuses;
  }

  // Request camera and storage together (for asset upload)
  static Future<bool> requestMediaPermissions(BuildContext context) async {
    final cameraGranted = await requestCameraPermission(context);
    final storageGranted = await requestStoragePermission(context);

    return cameraGranted && storageGranted;
  }

  // Check if permission is granted
  static Future<bool> isPermissionGranted(Permission permission) async {
    return await permission.isGranted;
  }

  // Check multiple permissions
  static Future<bool> arePermissionsGranted(
    List<Permission> permissions,
  ) async {
    for (final permission in permissions) {
      if (!await permission.isGranted) {
        return false;
      }
    }
    return true;
  }

  // Show dialog to open app settings
  static void _showPermissionDialog(
    BuildContext context,
    String title,
    String message,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                openAppSettings();
              },
              child: const Text('Open Settings'),
            ),
          ],
        );
      },
    );
  }

  // Helper to check Android version
  static Future<bool> _isAndroid13OrHigher() async {
    // This is a simplified check. In production, use platform_info or similar
    return await Permission.photos.status != PermissionStatus.restricted;
  }

  // Request all permissions on first app launch
  static Future<void> requestInitialPermissions(BuildContext context) async {
    // Request notification permission first (non-intrusive)
    await requestNotificationPermission(context);

    // Other permissions will be requested when needed
    // (e.g., camera when user tries to take a photo)
  }

  // Check and request permission with explanation
  static Future<bool> checkAndRequestPermission(
    BuildContext context,
    Permission permission,
    String permissionName,
    String explanation,
  ) async {
    final status = await permission.status;

    if (status.isGranted) {
      return true;
    }

    // Show explanation dialog first
    final shouldRequest = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('$permissionName Required'),
          content: Text(explanation),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Allow'),
            ),
          ],
        );
      },
    );

    if (shouldRequest == true) {
      final result = await permission.request();

      if (result.isPermanentlyDenied) {
        _showPermissionDialog(
          context,
          '$permissionName Required',
          'Please enable $permissionName permission in settings.',
        );
        return false;
      }

      return result.isGranted;
    }

    return false;
  }
}
