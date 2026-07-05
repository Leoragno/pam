import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/providers.dart';
import '../../../../core/l10n/app_strings.dart';

class LocationDeniedScreen extends ConsumerWidget {
  const LocationDeniedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.location_off_rounded, size: 72, color: Theme.of(context).colorScheme.error),
              const SizedBox(height: 24),
              Text(
                AppStrings.locationDeniedTitle,
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                AppStrings.locationDeniedMessage,
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: () => ref.read(locationServiceProvider).openAppSettings(),
                icon: const Icon(Icons.settings_rounded),
                label: const Text(AppStrings.openSettings),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Continua senza posizione'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
