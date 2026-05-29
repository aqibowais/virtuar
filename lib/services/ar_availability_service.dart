import 'package:flutter/services.dart';

enum ArCoreAvailability {
  supported,
  supportedNotInstalled,
  supportedApkTooOld,
  supportedInstalled,
  unsupportedDevice,
  unknown,
}

class ArAvailabilityResult {
  const ArAvailabilityResult({
    required this.availability,
    required this.canStartAr,
    required this.title,
    required this.message,
  });

  final ArCoreAvailability availability;
  final bool canStartAr;
  final String title;
  final String message;
}

class ArAvailabilityService {
  static const MethodChannel _channel =
      MethodChannel('com.example.virtuar/ar');

  static Future<ArAvailabilityResult> check() async {
    try {
      final status = await _channel.invokeMethod<String>('checkAvailability');
      return _mapStatus(status ?? 'UNKNOWN');
    } on MissingPluginException {
      return const ArAvailabilityResult(
        availability: ArCoreAvailability.unsupportedDevice,
        canStartAr: false,
        title: 'AR not available',
        message: 'ARCore checks are only implemented for Android.',
      );
    } on PlatformException catch (error) {
      return ArAvailabilityResult(
        availability: ArCoreAvailability.unknown,
        canStartAr: false,
        title: 'Could not check AR support',
        message: error.message ?? 'Unknown platform error.',
      );
    }
  }

  static ArAvailabilityResult _mapStatus(String status) {
    switch (status) {
      case 'SUPPORTED':
      case 'SUPPORTED_INSTALLED':
        return const ArAvailabilityResult(
          availability: ArCoreAvailability.supportedInstalled,
          canStartAr: true,
          title: 'AR ready',
          message: 'This device supports ARCore.',
        );
      case 'SUPPORTED_NOT_INSTALLED':
        return const ArAvailabilityResult(
          availability: ArCoreAvailability.supportedNotInstalled,
          canStartAr: false,
          title: 'Install Google Play Services for AR',
          message:
              'Your phone supports ARCore, but the AR service is missing. '
              'Install it from the Play Store, then try again.',
        );
      case 'SUPPORTED_APK_TOO_OLD':
        return const ArAvailabilityResult(
          availability: ArCoreAvailability.supportedApkTooOld,
          canStartAr: false,
          title: 'Update Google Play Services for AR',
          message:
              'The installed AR service is too old. Update it from the Play Store, '
              'then try again.',
        );
      case 'UNSUPPORTED_DEVICE_NOT_CAPABLE':
        return const ArAvailabilityResult(
          availability: ArCoreAvailability.unsupportedDevice,
          canStartAr: false,
          title: 'This phone cannot run ARCore',
          message:
              'Your device is not certified for ARCore. Sideloading the AR APK '
              'will not fix this because Google has not calibrated this phone\'s '
              'camera and motion sensors for AR.\n\n'
              'Use a supported device for the demo, such as Redmi Note 10/11/12, '
              'Samsung Galaxy A/S series, Pixel, or OnePlus models listed on '
              'developers.google.com/ar/devices.',
        );
      default:
        return const ArAvailabilityResult(
          availability: ArCoreAvailability.unknown,
          canStartAr: false,
          title: 'AR support unknown',
          message:
              'Could not confirm ARCore support on this device. If AR does not start, '
              'try a certified ARCore phone.',
        );
    }
  }
}
