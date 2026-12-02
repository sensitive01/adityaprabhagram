import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

/// Shared helper for optional device GPS capture and camera/gallery photo
/// selection with graceful permission handling and offline tag fallback.
class MediaCaptureHelper {
  MediaCaptureHelper._();

  static final ImagePicker _picker = ImagePicker();

  /// Captures the current device GPS position via [Geolocator], handling
  /// service/permission checks and showing a user-friendly message on failure.
  static Future<Position?> captureCurrentGps(BuildContext context) async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Location services are disabled. Please enable GPS or enter coordinates manually.',
              ),
            ),
          );
        }
        return null;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Location permission denied. You can still enter coordinates manually.',
              ),
            ),
          );
        }
        return null;
      }

      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Unable to fetch GPS automatically ($e). Please enter coordinates manually.',
            ),
          ),
        );
      }
      return null;
    }
  }

  /// Prompts the user to take a photo with the camera or pick one from the
  /// gallery, returning the local file path (or an offline tag if the current
  /// platform does not support camera/gallery plugins).
  static Future<String?> pickImagePath(
    BuildContext context, {
    required String fallbackPrefix,
  }) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take Photo (Camera)'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from Gallery'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return null;

    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
      );
      return file?.path;
    } catch (_) {
      final tag =
          '${fallbackPrefix}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Camera/gallery unavailable on this device; saved offline tag $tag.',
            ),
          ),
        );
      }
      return tag;
    }
  }
}
