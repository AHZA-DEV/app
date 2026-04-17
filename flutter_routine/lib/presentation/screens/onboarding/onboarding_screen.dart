import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/constants/habit_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import 'welcome_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  final _pages = const [
    _OnboardPageData(
      titleBefore: 'Presensi Habit\n',
      titleHighlight: 'Harian',
      subtitle:
          'Bangun konsistensi dengan cara yang paling sederhana. Cukup satu sentuhan.',
      previewIcon: 'water',
      previewName: 'Minum Air Putih',
      previewMeta: 'TARGET: 2L / HARI',
    ),
    _OnboardPageData(
      titleBefore: 'Tekan Sidik Jari,\n',
      titleHighlight: 'Selesai',
      subtitle:
          'Sentuh sekali, habitmu tercatat. Tidak perlu input panjang, tidak perlu scroll.',
      previewIcon: 'run',
      previewName: 'Olahraga 30 Menit',
      previewMeta: 'CHECK-IN HARIAN',
    ),
    _OnboardPageData(
      titleBefore: 'Lihat Rekap\n',
      titleHighlight: 'Progresmu',
      subtitle:
          'Pantau konsistensi lewat kalender, heatmap, dan streak. Rayakan setiap kemajuan.',
      previewIcon: 'target',
      previewName: 'Streak 12 Hari',
      previewMeta: 'KEEP GOING 🔥',
    ),
  ];

  void _next() {
    if (_index < _pages.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _pages.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header: ROUTINE + LEWATI
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 16, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ROUTINE',
                    style: AppTheme.brandLogoStyle(
                      color: AppColors.primaryDark,
                      size: 18,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                            builder: (_) => const WelcomeScreen()),
                      );
                    },
                    child: const Text(
                      'LEWATI',
                      style: TextStyle(
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) => _OnboardPage(data: _pages[i]),
              ),
            ),
            // Page indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: i == _index ? 28 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == _index
                        ? AppColors.primary
                        : AppColors.primary.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _next,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(isLast ? 'Mulai' : 'Mulai Sekarang'),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded, size: 20),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                'Sudah punya akun? Masuk',
                style: TextStyle(
                  color: AppColors.textSecondaryLight,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardPageData {
  final String titleBefore;
  final String titleHighlight;
  final String subtitle;
  final String previewIcon;
  final String previewName;
  final String previewMeta;
  const _OnboardPageData({
    required this.titleBefore,
    required this.titleHighlight,
    required this.subtitle,
    required this.previewIcon,
    required this.previewName,
    required this.previewMeta,
  });
}

class _OnboardPage extends StatelessWidget {
  final _OnboardPageData data;
  const _OnboardPage({required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 28, 28, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Heading display besar dengan 1 kata highlight hijau
          RichText(
            text: TextSpan(
              style: AppTheme.displayStyle(
                color: AppColors.textPrimaryLight,
                size: 44,
                weight: FontWeight.w800,
              ),
              children: [
                TextSpan(text: data.titleBefore),
                TextSpan(
                  text: data.titleHighlight,
                  style: AppTheme.displayStyle(
                    color: AppColors.primaryDark,
                    size: 44,
                    weight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
          const SizedBox(height: 16),
          Text(
            data.subtitle,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.textSecondaryLight,
              height: 1.55,
            ),
          ).animate().fadeIn(delay: 150.ms, duration: 400.ms),
          const Spacer(),
          // Preview card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primaryMid, AppColors.primary],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(HabitIcons.get(data.previewIcon),
                      color: Colors.white),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data.previewName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        data.previewMeta,
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.more_vert_rounded,
                    color: AppColors.textSecondaryLight),
              ],
            ),
          ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.15, end: 0),
          const SizedBox(height: 28),
          // Fingerprint preview
          Center(
            child: Container(
              width: 74,
              height: 74,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryMid, AppColors.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(Icons.fingerprint_rounded,
                  color: Colors.white, size: 36),
            )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .scaleXY(
                    begin: 1,
                    end: 1.06,
                    duration: 1200.ms,
                    curve: Curves.easeInOut),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
