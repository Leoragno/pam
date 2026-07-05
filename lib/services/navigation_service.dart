import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

enum NavigationApp { googleMaps, waze, system }

class NavigationService {
  Future<bool> canLaunchWaze() async {
    final uri = Uri.parse('waze://');
    return canLaunchUrl(uri);
  }

  Future<void> openDirections({
    required double latitude,
    required double longitude,
    required NavigationApp app,
  }) async {
    HapticFeedback.lightImpact();
    final Uri uri;
    switch (app) {
      case NavigationApp.googleMaps:
        uri = Uri.parse(
          'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude&travelmode=driving',
        );
      case NavigationApp.waze:
        final wazeUri = Uri.parse('waze://?ll=$latitude,$longitude&navigate=yes');
        if (await canLaunchUrl(wazeUri)) {
          await launchUrl(wazeUri, mode: LaunchMode.externalApplication);
          return;
        }
        uri = Uri.parse('https://waze.com/ul?ll=$latitude,$longitude&navigate=yes');
      case NavigationApp.system:
        uri = Uri.parse('geo:$latitude,$longitude?q=$latitude,$longitude');
    }

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Impossibile aprire la navigazione');
    }
  }

  Future<void> sharePlace({
    required String name,
    required double latitude,
    required double longitude,
  }) async {
    final url = 'https://www.openstreetmap.org/?mlat=$latitude&mlon=$longitude#map=17/$latitude/$longitude';
    final text = '$name\n$url';
    final uri = Uri.parse('mailto:?subject=${Uri.encodeComponent(name)}&body=${Uri.encodeComponent(text)}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void debugLog(String message) {
    if (kDebugMode) debugPrint('[Navigation] $message');
  }
}
