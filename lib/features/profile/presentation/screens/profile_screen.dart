import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/config/providers.dart';
import '../../../../core/l10n/app_strings.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(authUserProvider);
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.profile)),
      body: ListView(
        children: [
          userAsync.when(
            data: (user) => ListTile(
              leading: CircleAvatar(
                child: Text(user?.initials ?? 'W'),
              ),
              title: Text(user?.displayName ?? user?.email ?? 'Utente Wayra'),
              subtitle: Text(user?.isAnonymous == true ? 'Sessione anonima' : (user?.email ?? '')),
            ),
            loading: () => const ListTile(title: Text('Caricamento...')),
            error: (error, stack) => const ListTile(title: Text('Errore profilo')),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.favorite_rounded),
            title: const Text(AppStrings.favorites),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push('/favorites'),
          ),
          ListTile(
            leading: const Icon(Icons.dark_mode_rounded),
            title: const Text(AppStrings.settings),
            subtitle: Text(_themeLabel(themeMode)),
            onTap: () => _showThemePicker(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.wifi_off_rounded),
            title: const Text('Modalità offline'),
            onTap: () => context.push('/offline'),
          ),
          ListTile(
            leading: const Icon(Icons.logout_rounded),
            title: const Text('Esci'),
            onTap: () async {
              await ref.read(supabaseServiceProvider).signOut();
              ref.invalidate(authUserProvider);
            },
          ),
        ],
      ),
    );
  }

  String _themeLabel(ThemeModeOption mode) => switch (mode) {
        ThemeModeOption.light => AppStrings.lightMode,
        ThemeModeOption.dark => AppStrings.darkMode,
        ThemeModeOption.system => AppStrings.systemTheme,
      };

  void _showThemePicker(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<ThemeModeOption>(
              title: Text(_themeLabel(ThemeModeOption.light)),
              value: ThemeModeOption.light,
              groupValue: ref.read(themeModeProvider),
              onChanged: (v) {
                if (v != null) {
                  ref.read(themeModeProvider.notifier).setMode(v);
                  Navigator.pop(ctx);
                }
              },
            ),
            RadioListTile<ThemeModeOption>(
              title: Text(_themeLabel(ThemeModeOption.dark)),
              value: ThemeModeOption.dark,
              groupValue: ref.read(themeModeProvider),
              onChanged: (v) {
                if (v != null) {
                  ref.read(themeModeProvider.notifier).setMode(v);
                  Navigator.pop(ctx);
                }
              },
            ),
            RadioListTile<ThemeModeOption>(
              title: Text(_themeLabel(ThemeModeOption.system)),
              value: ThemeModeOption.system,
              groupValue: ref.read(themeModeProvider),
              onChanged: (v) {
                if (v != null) {
                  ref.read(themeModeProvider.notifier).setMode(v);
                  Navigator.pop(ctx);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
