import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'debug_utils.dart';

class ImageUtils {
  static final ImagePicker _picker = ImagePicker();

  static Future<File?> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      print('Error picking image: $e');
      return null;
    }
  }

  static Future<List<File>> pickMultipleImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(imageQuality: 80);

      return images.map((image) => File(image.path)).toList();
    } catch (e) {
      print('Error picking multiple images: $e');
      return [];
    }
  }

  static Future<File?> captureFromBoundary(GlobalKey key) async {
    try {
      DebugUtils.log('Starting capture from boundary...');

      // Wait for frame to complete rendering
      await Future.delayed(const Duration(milliseconds: 100));

      // Get render object
      final RenderObject? renderObject = key.currentContext?.findRenderObject();
      if (renderObject == null) {
        DebugUtils.logError(
          'RenderObject is null',
          'Context or RenderObject not found',
        );
        return null;
      }

      if (renderObject is! RenderRepaintBoundary) {
        DebugUtils.logError(
          'RenderObject is not RenderRepaintBoundary',
          'Wrong render object type: ${renderObject.runtimeType}',
        );
        return null;
      }

      final RenderRepaintBoundary boundary = renderObject;
      DebugUtils.log('RepaintBoundary found, capturing image...');

      // Capture image with higher pixel ratio for better quality
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      DebugUtils.log(
        'Image captured with size: ${image.width}x${image.height}',
      );

      // Convert to bytes
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (byteData == null) {
        DebugUtils.logError(
          'ByteData is null',
          'Failed to convert image to bytes',
        );
        return null;
      }

      final Uint8List pngBytes = byteData.buffer.asUint8List();
      DebugUtils.log(
        'Image converted to bytes, size: ${pngBytes.length} bytes',
      );

      // Get appropriate directory
      Directory directory;
      if (Platform.isAndroid) {
        // Request appropriate permissions for Android
        Map<Permission, PermissionStatus> statuses = await [
          Permission.storage,
          Permission.photos,
          Permission.manageExternalStorage,
        ].request();

        DebugUtils.log('Permission statuses: $statuses');

        // Use app's external directory instead of system Download folder
        directory =
            await getExternalStorageDirectory() ??
            await getApplicationDocumentsDirectory();
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      DebugUtils.log('Save directory: ${directory.path}');

      // Create file with timestamp
      final String timestamp = DebugUtils.getFormattedTimestamp();
      final File file = File('${directory.path}/post_ig_$timestamp.png');

      // Write file
      await file.writeAsBytes(pngBytes);

      DebugUtils.log('File saved successfully at: ${file.path}');
      return file;
    } catch (e, stackTrace) {
      DebugUtils.logError('Error capturing image', e, stackTrace);
      return null;
    }
  }

  static Future<bool> saveImageToGallery(File imageFile) async {
    try {
      DebugUtils.log('Checking if image file exists: ${imageFile.path}');

      if (Platform.isAndroid) {
        // For Android, the file is already saved in external storage
        // Just check if file exists and is readable
        if (await imageFile.exists()) {
          final fileSize = await imageFile.length();
          DebugUtils.log(
            'Image saved successfully at: ${imageFile.path} (${fileSize} bytes)',
          );
          return true;
        } else {
          DebugUtils.logError(
            'File does not exist after saving',
            'File path: ${imageFile.path}',
          );
          return false;
        }
      } else {
        // For other platforms, you might want to implement platform-specific saving
        final exists = await imageFile.exists();
        DebugUtils.log('File exists check for other platforms: $exists');
        return exists;
      }
    } catch (e) {
      DebugUtils.logError('Error checking saved image', e);
      return false;
    }
  }
}
