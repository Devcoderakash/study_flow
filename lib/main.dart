import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/student_profile.dart';
import 'providers/study_provider.dart';
import 'screens/dashboard_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/subjects_screen.dart';
import 'theme/app_palette.dart';
import 'widgets/mindful_art.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StudyTrackerApp());
}

class StudyTrackerApp extends StatelessWidget {
  const StudyTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => StudyProvider()..init(),
      child: Consumer<StudyProvider>(
        builder: (context, provider, _) {
          return MaterialApp(
            title: 'Study Tracker',
            debugShowCheckedModeBanner: false,
            themeMode: provider.themeMode,
            theme: AppPalette.buildTheme(Brightness.light),
            darkTheme: AppPalette.buildTheme(Brightness.dark),
            home: const SplashGate(child: AppShell()),
          );
        },
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudyProvider>();
    final screens = <Widget>[
      HomeScreen(
        onOpenSubjects: () => setState(() => _index = 1),
        onOpenProgress: () => setState(() => _index = 2),
        onOpenProfile: () => setState(() => _index = 3),
      ),
      const SubjectsScreen(),
      const DashboardScreen(),
      const ProfileScreen(),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 840;

        Widget bodyContent;
        if (provider.isLoading) {
          bodyContent = const Center(child: CircularProgressIndicator());
        } else if (provider.error != null) {
          bodyContent = _ErrorView(
            message: provider.error!,
            onRetry: () => context.read<StudyProvider>().init(),
          );
        } else {
          final stack = IndexedStack(
            index: _index,
            children: screens,
          );
          bodyContent = isWide
              ? Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1020),
                    child: stack,
                  ),
                )
              : stack;
        }

        if (isWide) {
          return Scaffold(
            body: Row(
              children: [
                _WebSidebar(
                  selectedIndex: _index,
                  onSelect: (i) => setState(() => _index = i),
                  provider: provider,
                ),
                Expanded(child: bodyContent),
              ],
            ),
          );
        }

        return Scaffold(
          body: bodyContent,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book_rounded),
                label: 'Subjects',
              ),
              NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights_rounded),
                label: 'Progress',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WebSidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final StudyProvider provider;

  const _WebSidebar({
    required this.selectedIndex,
    required this.onSelect,
    required this.provider,
  });

  static const _items = <(IconData, IconData, String)>[
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.menu_book_outlined, Icons.menu_book_rounded, 'Explore'),
    (Icons.insights_outlined, Icons.insights_rounded, 'Progress'),
    (Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    const profile = StudentProfile.akash;

    return Container(
      width: 248,
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkCard : Colors.white,
        border: Border(
          right: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 22, 16, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const MindfulBrandMark(size: 32),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'StudyFlow',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.3,
                            ),
                      ),
                      Text(
                        'Syllabus Tracker',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 28),
              for (var i = 0; i < _items.length; i++) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Material(
                    color: selectedIndex == i
                        ? (isDark ? const Color(0xFF204541) : AppPalette.mintTint)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => onSelect(i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        child: Row(
                          children: [
                            Icon(
                              selectedIndex == i ? _items[i].$2 : _items[i].$1,
                              size: 21,
                              color: selectedIndex == i
                                  ? (isDark ? const Color(0xFF7AD6CF) : AppPalette.forestTeal)
                                  : scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _items[i].$3,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: selectedIndex == i ? FontWeight.w800 : FontWeight.w600,
                                    color: selectedIndex == i
                                        ? (isDark ? const Color(0xFF7AD6CF) : AppPalette.forestTeal)
                                        : scheme.onSurface,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? AppPalette.darkPillBg : AppPalette.mint.surface,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${provider.overallPercent}% Complete',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : AppPalette.forestTeal,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${provider.doneTopics} of ${provider.totalTopics} topics',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: provider.overallProgress,
                        minHeight: 6,
                        backgroundColor: Colors.white.withValues(alpha: isDark ? 0.14 : 0.7),
                        valueColor: const AlwaysStoppedAnimation<Color>(AppPalette.forestTeal),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => onSelect(3),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 18,
                        backgroundImage: AssetImage('assets/images/profile.jpg'),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            Text(
                              profile.enrollmentNumber,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded, size: 48, color: scheme.error),
            const SizedBox(height: 12),
            Text(message, style: Theme.of(context).textTheme.bodyLarge, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
