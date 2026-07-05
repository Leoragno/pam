import '../../../../services/supabase_service.dart';
import '../../domain/models/place_report.dart';
import '../../domain/repositories/reports_repository.dart';

class ReportsRepositoryImpl implements ReportsRepository {
  ReportsRepositoryImpl(this._supabase);

  final SupabaseService _supabase;

  @override
  Future<void> submitReport(PlaceReport report) async {
    if (!_supabase.isConfigured || _supabase.client == null) {
      throw StateError('Supabase non configurato per le segnalazioni');
    }
    final userId = _supabase.client?.auth.currentUser?.id;
    await _supabase.client?.from('place_reports').insert({
      ...report.toJson(),
      'user_id': userId,
    });
  }
}
