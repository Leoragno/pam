import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/config/providers.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../places/domain/models/place.dart';
import '../../domain/models/place_report.dart';

class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key, this.place});

  final Place? place;

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  ReportType _type = ReportType.wrongInfo;
  final _descriptionController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    try {
      final place = widget.place;
      final report = PlaceReport(
        id: const Uuid().v4(),
        placeId: place?.id,
        reportType: _type,
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        latitude: place?.latitude ?? 0,
        longitude: place?.longitude ?? 0,
        createdAt: DateTime.now(),
      );
      await ref.read(reportsRepositoryProvider).submitReport(report);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Segnalazione inviata. Grazie!')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Errore: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.reportProblem)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (widget.place != null)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(widget.place!.name),
              subtitle: Text(widget.place!.displayAddress),
            ),
          const SizedBox(height: 16),
          Text('Tipo di segnalazione', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...ReportType.values.map(
            (t) => RadioListTile<ReportType>(
              title: Text(t.label),
              value: t,
              groupValue: _type,
              onChanged: (v) {
                if (v != null) setState(() => _type = v);
              },
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _descriptionController,
            decoration: const InputDecoration(
              labelText: 'Descrizione (opzionale)',
              border: OutlineInputBorder(),
            ),
            maxLines: 4,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            child: _submitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Invia segnalazione'),
          ),
        ],
      ),
    );
  }
}
