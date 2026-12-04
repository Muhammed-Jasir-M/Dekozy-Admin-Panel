import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;

class APIConstants {
  static String _getConfigValue(String key, {String fallback = ''}) {
    if (kReleaseMode) {
      try {
        final remoteValue = FirebaseRemoteConfig.instance.getString(key);
        if (remoteValue.isNotEmpty) return remoteValue;
      } catch (_) {}
    }
    if (dotenv.isInitialized) {
      final envValue = dotenv.env[key];
      if (envValue != null && envValue.isNotEmpty) return envValue;
    }
    return fallback;
  }

  // Use Remote Config in production with dotenv fallback
  static String get cloudinaryCloudName =>
      _getConfigValue('CLOUDINARY_CLOUD_NAME');

  static String get cloudinaryApiKey => _getConfigValue('CLOUDINARY_API_KEY');

  static String get cloudinaryApiSecret =>
      _getConfigValue('CLOUDINARY_API_SECRET');

  static String get cloudinaryUploadPreset => _getConfigValue(
        'CLOUDINARY_UPLOAD_PRESET',
        fallback: 'aura_kart_preset',
      );

  static String getCloudinaryUploadUrl(String cloudName, String resourceType) {
    return 'https://api.cloudinary.com/v1_1/$cloudName/$resourceType/upload';
  }

  static String getCloudinaryDeleteUrl(String cloudName, String resourceType) {
    return 'https://api.cloudinary.com/v1_1/$cloudName/$resourceType/destroy';
  }
}
