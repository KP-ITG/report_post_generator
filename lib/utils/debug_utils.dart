import 'dart:io';
import 'package:flutter/foundation.dart';

class DebugUtils {
  static void log(String message) {
    if (kDebugMode) {
      print('[PostIG Debug] $message');
    }
  }

  static void logError(
    String message,
    dynamic error, [
    StackTrace? stackTrace,
  ]) {
    if (kDebugMode) {
      print('[PostIG Error] $message: $error');
      if (stackTrace != null) {
        print('[PostIG StackTrace] $stackTrace');
      }
    }
  }

  static Future<void> logSystemInfo() async {
    if (kDebugMode) {
      log('Platform: ${Platform.operatingSystem}');
      log('Platform version: ${Platform.operatingSystemVersion}');
      log('Dart version: ${Platform.version}');
    }
  }

  static String getFormattedTimestamp() {
    final now = DateTime.now();
    return '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_'
        '${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';
  }
}
