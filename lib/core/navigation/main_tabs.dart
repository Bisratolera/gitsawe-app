// lib/core/navigation/main_tabs.dart
import 'package:flutter/material.dart';
import '../../screen/today_screen.dart';
import '../../screen/daily_gitsawe_screen.dart';
import '../../screen/teachings_screen.dart';
import '../../screen/calendar_screen.dart';
import '../../screen/mahlet_screen.dart';
import '../../screen/search_screen.dart';
import '../../screen/more_screen.dart';

/// One builder per tab, in AppBottomNav's index order.
/// No route names, no table to keep in sync — if this list and
/// AppBottomNav's items list have the same length and order,
/// it's correct by construction.
final List<WidgetBuilder> mainTabBuilders = [
  (_) => const TodayScreen(),        // 0 — Today
  (_) => const DailyGitsaweScreen(), // 1 — Daily
  (_) => const TeachingsScreen(),    // 2 — Teachings
  (_) => const CalendarScreen(),     // 3 — Calendar
  (_) => const MahletScreen(),       // 4 — Mahlet
  (_) => const SearchScreen(),       // 5 — Search
  (_) => const MoreScreen(),         // 6 — More
];

/// Allows any descendant inside [MainShellScreen] to switch the active tab
/// without rebuilding or losing state of sibling tabs.
class MainShellScope extends InheritedWidget {
  final int currentIndex;
  final ValueChanged<int> switchTab;

  const MainShellScope({
    super.key,
    required this.currentIndex,
    required this.switchTab,
    required super.child,
  });

  static MainShellScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<MainShellScope>();
  }

  @override
  bool updateShouldNotify(MainShellScope oldWidget) =>
      oldWidget.currentIndex != currentIndex;
}

/// Persistent tab host that lazily builds each main tab on first visit and
/// preserves its state across tab switches.
class MainShellScreen extends StatefulWidget {
  final int initialIndex;

  const MainShellScreen({super.key, this.initialIndex = 0});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late int _currentIndex;
  late final List<Widget?> _tabs;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, mainTabBuilders.length - 1);
    _tabs = List<Widget?>.filled(mainTabBuilders.length, null);
    _tabs[_currentIndex] = mainTabBuilders[_currentIndex](context);
  }

  void _switchTab(int index) {
    final target = index.clamp(0, mainTabBuilders.length - 1);
    if (target == _currentIndex) return;
    setState(() {
      _currentIndex = target;
      _tabs[target] ??= mainTabBuilders[target](context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MainShellScope(
      currentIndex: _currentIndex,
      switchTab: _switchTab,
      child: IndexedStack(
        index: _currentIndex,
        children: [
          for (var i = 0; i < mainTabBuilders.length; i++)
            _tabs[i] ?? const SizedBox.shrink(),
        ],
      ),
    );
  }
}

void goToMainTab(BuildContext context, int index) {
  final shell = MainShellScope.maybeOf(context);
  if (shell != null) {
    shell.switchTab(index);
    return;
  }
  Navigator.of(context).pushReplacement(
    MaterialPageRoute(builder: mainTabBuilders[index]),
  );
}