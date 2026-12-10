import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/study_provider.dart';
import '../theme/app_palette.dart';

class SplashGate extends StatefulWidget {
  final Widget child;
  const SplashGate({super.key, required this.child});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  bool _minDurationElapsed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.86, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();

    Future.delayed(const Duration(milliseconds: 1650), () {
      if (mounted) {
        setState(() => _minDurationElapsed = true);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudyProvider>();
    final showApp = _minDurationElapsed && !provider.isLoading;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: showApp
          ? KeyedSubtree(key: const ValueKey('app'), child: widget.child)
          : _SplashBody(fade: _fade, scale: _scale),
    );
  }
}

class _SplashBody extends StatelessWidget {
  final Animation<double> fade;
  final Animation<double> scale;

  const _SplashBody({required this.fade, required this.scale});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      key: const ValueKey('splash'),
      body: Stack(
        children: [
          // Soft pastel corner blobs matching MindfulMe aesthetic
          Positioned(
            top: -80,
            left: -70,
            child: _PastelBlob(
              size: 240,
              color: isDark
                  ? AppPalette.peach.accent.withValues(alpha: 0.14)
                  : AppPalette.butter.surface,
            ),
          ),
          Positioned(
            top: -50,
            right: -60,
            child: _PastelBlob(
              size: 200,
              color: isDark
                  ? AppPalette.mint.accent.withValues(alpha: 0.14)
                  : AppPalette.mint.surface,
            ),
          ),
          Positioned(
            bottom: -90,
            left: -40,
            child: _PastelBlob(
              size: 260,
              color: isDark
                  ? AppPalette.lavender.accent.withValues(alpha: 0.14)
                  : AppPalette.lavender.surface,
            ),
          ),
          Positioned(
            bottom: -70,
            right: -60,
            child: _PastelBlob(
              size: 220,
              color: isDark
                  ? AppPalette.peach.accent.withValues(alpha: 0.10)
                  : AppPalette.peach.surface,
            ),
          ),
          Center(
            child: FadeTransition(
              opacity: fade,
              child: ScaleTransition(
                scale: scale,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: AppPalette.forestTeal.withValues(alpha: 0.16),
                            blurRadius: 28,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.asset(
                        'assets/images/app_logo.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'StudyFlow',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.6,
                            color: isDark ? Colors.white : AppPalette.forestTeal,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'A calmer mind, a sharper syllabus.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PastelBlob extends StatelessWidget {
  final double size;
  final Color color;
  const _PastelBlob({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.75),
      ),
    );
  }
}
