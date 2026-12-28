import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../engine/plugin_manager.dart';
import '../library/library_controller.dart';
import '../reader/reader_controller.dart';
import 'settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<String?> tokenAsync = ref.watch(authTokenProvider);
    final String activeSource = ref.watch(activeSourceIdProvider);
    final double fontSize = ref.watch(readerFontSizeProvider);
    final String readerTheme = ref.watch(readerThemeModeProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
      children: <Widget>[
        const _SectionTitle('Akun & Sinkronisasi Neon'),
        tokenAsync.when(
          loading: () => const ListTile(title: Text('Memeriksa sesi...')),
          error: (_, __) => const ListTile(title: Text('Gagal membaca sesi')),
          data: (String? token) {
            final bool loggedIn = token != null && token.isNotEmpty;
            return Card(
              child: ListTile(
                leading: Icon(
                  loggedIn ? LucideIcons.userCheck : LucideIcons.user,
                  color: AppTheme.primary,
                ),
                title: Text(
                  loggedIn ? 'Terhubung ke Neon' : 'Belum Login',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  loggedIn
                      ? 'Bookmark & riwayat baca otomatis disinkronkan.'
                      : 'Login/register untuk simpan bookmark lintas perangkat.',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: loggedIn
                    ? TextButton(
                        onPressed: () =>
                            ref.read(authControllerProvider.notifier).logout(),
                        child: const Text('Keluar'),
                      )
                    : ElevatedButton(
                        onPressed: () => _openAuthDialog(context, ref),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Masuk'),
                      ),
              ),
            );
          },
        ),
        const SizedBox(height: 18),
        const _SectionTitle('Preferensi Baca'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Ukuran Font Default: ${fontSize.toStringAsFixed(0)} px',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Slider(
                  min: 13,
                  max: 26,
                  value: fontSize,
                  onChanged: (double v) =>
                      ref.read(readerFontSizeProvider.notifier).state = v,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tema Reader',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: <Widget>[
                    ChoiceChip(
                      label: const Text('Terang'),
                      selected: readerTheme == 'light',
                      onSelected: (_) => ref
                          .read(readerThemeModeProvider.notifier)
                          .state = 'light',
                    ),
                    ChoiceChip(
                      label: const Text('Sepia'),
                      selected: readerTheme == 'sepia',
                      onSelected: (_) => ref
                          .read(readerThemeModeProvider.notifier)
                          .state = 'sepia',
                    ),
                    ChoiceChip(
                      label: const Text('Gelap'),
                      selected: readerTheme == 'dark',
                      onSelected: (_) => ref
                          .read(readerThemeModeProvider.notifier)
                          .state = 'dark',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        const _SectionTitle('Platform Aktif'),
        Card(
          child: Column(
            children: PluginManager.availablePlugins.map((PluginInfo plugin) {
              return RadioListTile<String>(
                title: Text(plugin.name),
                value: plugin.id,
                groupValue: activeSource,
                onChanged: (String? value) {
                  if (value != null) {
                    ref.read(activeSourceIdProvider.notifier).state = value;
                  }
                },
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 18),
        const _SectionTitle('Tentang Aplikasi'),
        const Card(
          child: ListTile(
            leading: Icon(LucideIcons.info, color: AppTheme.textSecondary),
            title: Text(AppConstants.appName),
            subtitle: Text('Versi ${AppConstants.appVersion} • Flutter + QuickJS'),
          ),
        ),
      ],
    );
  }

  void _openAuthDialog(BuildContext context, WidgetRef ref) {
    final TextEditingController emailCtrl = TextEditingController();
    final TextEditingController userCtrl = TextEditingController();
    final TextEditingController passCtrl = TextEditingController();
    bool isRegister = false;

    showDialog<void>(
      context: context,
      builder: (BuildContext ctx) {
        return StatefulBuilder(
          builder: (BuildContext _, StateSetter setState) {
            return AlertDialog(
              title: Text(isRegister ? 'Daftar Akun' : 'Login'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  if (isRegister)
                    TextField(
                      controller: userCtrl,
                      decoration: const InputDecoration(labelText: 'Username'),
                    ),
                  TextField(
                    controller: passCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => setState(() => isRegister = !isRegister),
                    child: Text(
                      isRegister
                          ? 'Sudah punya akun? Login'
                          : 'Belum punya akun? Daftar',
                    ),
                  ),
                ],
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final AuthController auth =
                        ref.read(authControllerProvider.notifier);
                    final bool ok = isRegister
                        ? await auth.register(
                            email: emailCtrl.text.trim(),
                            username: userCtrl.text.trim(),
                            password: passCtrl.text,
                          )
                        : await auth.login(
                            email: emailCtrl.text.trim(),
                            password: passCtrl.text,
                          );
                    if (ctx.mounted && ok) {
                      Navigator.of(ctx).pop();
                    }
                  },
                  child: Text(isRegister ? 'Daftar' : 'Login'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: AppTheme.textSecondary,
        ),
      ),
    );
  }
}
