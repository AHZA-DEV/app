import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/habit_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../providers/habit_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/user_provider.dart';
import '../habit/add_habit_screen.dart';
import '../habit/habit_list_screen.dart';
import '../splash_screen.dart';

class ProfilScreen extends ConsumerWidget {
  const ProfilScreen({super.key});

  Future<void> _editName(BuildContext context, WidgetRef ref) async {
    final user = ref.read(userProfileProvider);
    final controller = TextEditingController(text: user?.name ?? '');
    final newName = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Ubah Nama'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Nama panggilan'),
          autofocus: true,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          TextButton(
            onPressed: () =>
                Navigator.pop(context, controller.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (newName != null && newName.isNotEmpty) {
      await ref.read(userProfileProvider.notifier).save(newName);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProfileProvider);
    final theme = ref.watch(themeModeProvider);
    final settings = ref.watch(settingsProvider);
    final habits = ref.watch(habitListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.white.withValues(alpha: 0.25),
                  child: Text(
                    (user?.name ?? 'U').substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name ?? 'Sahabat Routine',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${habits.length} habit aktif',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_rounded, color: Colors.white),
                  onPressed: () => _editName(context, ref),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Section: Habits
          _SectionTitle('Habits'),
          _MenuTile(
            icon: Icons.list_alt_rounded,
            title: 'Daftar Habit',
            subtitle: 'Kelola, edit, atau hapus habit',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const HabitListScreen()),
            ),
          ),
          _MenuTile(
            icon: Icons.add_circle_outline_rounded,
            title: 'Tambah Habit',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AddHabitScreen()),
            ),
          ),
          const SizedBox(height: 20),
          _SectionTitle('Preferensi'),
          _MenuTile(
            icon: Icons.palette_outlined,
            title: 'Tema',
            subtitle: _themeLabel(theme),
            onTap: () => _showThemeSheet(context, ref),
          ),
          _MenuTile(
            icon: Icons.notifications_outlined,
            title: 'Pengingat Harian',
            subtitle: settings.notificationEnabled
                ? 'Aktif • ${_formatTime(settings.reminderTime)}'
                : 'Nonaktif',
            trailing: Switch(
              value: settings.notificationEnabled,
              onChanged: (v) =>
                  ref.read(settingsProvider.notifier).setEnabled(v),
            ),
            onTap: () => _pickTime(context, ref),
          ),
          const SizedBox(height: 20),
          _SectionTitle('Lainnya'),
          _MenuTile(
            icon: Icons.info_outline_rounded,
            title: 'Tentang ROUTINE',
            subtitle: 'Versi 1.0.0',
            onTap: () => _showAbout(context),
          ),
          _MenuTile(
            icon: Icons.refresh_rounded,
            title: 'Muat Ulang',
            subtitle: 'Kembali ke splash screen',
            onTap: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const SplashScreen()),
                (_) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Terang';
      case ThemeMode.dark:
        return 'Gelap';
      case ThemeMode.system:
        return 'Ikuti Sistem';
    }
  }

  String _formatTime(TimeOfDay t) {
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  Future<void> _showThemeSheet(BuildContext context, WidgetRef ref) async {
    final current = ref.read(themeModeProvider);
    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            const Text('Pilih Tema',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
            const SizedBox(height: 16),
            ...ThemeMode.values.map((m) => RadioListTile<ThemeMode>(
                  title: Text(_themeLabel(m)),
                  value: m,
                  groupValue: current,
                  onChanged: (v) {
                    if (v != null) {
                      ref.read(themeModeProvider.notifier).set(v);
                      Navigator.pop(context);
                    }
                  },
                )),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _pickTime(BuildContext context, WidgetRef ref) async {
    final current = ref.read(settingsProvider).reminderTime;
    final picked = await showTimePicker(context: context, initialTime: current);
    if (picked != null) {
      await ref.read(settingsProvider.notifier).setTime(picked);
    }
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'ROUTINE',
      applicationVersion: '1.0.0',
      applicationIcon: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.fingerprint_rounded, color: Colors.white),
      ),
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 12),
          child: Text(
            'Habit tracker dengan mekanisme presensi unik. '
            'Semua data disimpan di perangkatmu (offline-first).',
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          letterSpacing: 0.6,
          fontWeight: FontWeight.w700,
          color: Theme.of(context)
              .textTheme
              .bodySmall
              ?.color
              ?.withValues(alpha: 0.7),
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback onTap;
  const _MenuTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing: trailing ?? const Icon(Icons.chevron_right_rounded),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        onTap: onTap,
      ),
    );
  }
}
