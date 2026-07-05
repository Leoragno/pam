import 'package:equatable/equatable.dart';

class PlaceOpeningHours extends Equatable {
  const PlaceOpeningHours({
    this.raw,
    this.isOpenNow,
  });

  final String? raw;
  final bool? isOpenNow;

  String get statusLabel {
    if (isOpenNow == true) return 'Aperto';
    if (isOpenNow == false) return 'Chiuso';
    return 'Orari non disponibili';
  }

  bool get hasReliableStatus => isOpenNow != null;

  factory PlaceOpeningHours.fromOsm(String? openingHours) {
    if (openingHours == null || openingHours.isEmpty) {
      return const PlaceOpeningHours();
    }
    return PlaceOpeningHours(raw: openingHours, isOpenNow: _guessOpen(openingHours));
  }

  static bool? _guessOpen(String raw) {
    final lower = raw.toLowerCase();
    if (lower == '24/7' || lower.contains('mo-su')) return true;
    return null;
  }

  @override
  List<Object?> get props => [raw, isOpenNow];
}
