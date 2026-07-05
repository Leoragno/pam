import '../models/place_report.dart';

abstract class ReportsRepository {
  Future<void> submitReport(PlaceReport report);
}
