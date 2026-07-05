import 'package:equatable/equatable.dart';

enum ReportType {
  missingPlace,
  wrongInfo,
  closed,
  other,
}

extension ReportTypeX on ReportType {
  String get id => switch (this) {
        ReportType.missingPlace => 'missing_place',
        ReportType.wrongInfo => 'wrong_info',
        ReportType.closed => 'closed',
        ReportType.other => 'other',
      };

  String get label => switch (this) {
        ReportType.missingPlace => 'Luogo mancante',
        ReportType.wrongInfo => 'Informazione errata',
        ReportType.closed => 'Luogo chiuso',
        ReportType.other => 'Altro',
      };

  static ReportType fromId(String id) {
    return ReportType.values.firstWhere(
      (t) => t.id == id,
      orElse: () => ReportType.other,
    );
  }
}

class PlaceReport extends Equatable {
  const PlaceReport({
    required this.id,
    this.userId,
    this.placeId,
    required this.reportType,
    this.description,
    required this.latitude,
    required this.longitude,
    this.status = 'pending',
    required this.createdAt,
  });

  final String id;
  final String? userId;
  final String? placeId;
  final ReportType reportType;
  final String? description;
  final double latitude;
  final double longitude;
  final String status;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'place_id': placeId,
        'report_type': reportType.id,
        'description': description,
        'latitude': latitude,
        'longitude': longitude,
        'status': status,
      };

  @override
  List<Object?> get props => [id, placeId, reportType];
}
