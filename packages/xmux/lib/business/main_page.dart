import 'package:easy_localization/easy_localization.dart';
// flutter_adaptive_scaffold takes the Flutter SDK's NavigationDestination.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' show NavigationDestination;
import 'package:flutter_adaptive_scaffold/flutter_adaptive_scaffold.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide NavigationDestination;

import '../foundation/localization/locale_keys.dart';

class MainPage extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainPage({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.calendar_today_outlined),
          selectedIcon: const Icon(Icons.calendar_today),
          label: LocaleKeys.Calendar_Calendar.tr(),
        ),
        NavigationDestination(
          icon: const Icon(Icons.chat_outlined),
          selectedIcon: const Icon(Icons.chat),
          label: LocaleKeys.Community_Community.tr(),
        ),
        NavigationDestination(
          icon: const Icon(Icons.school_outlined),
          selectedIcon: const Icon(Icons.school),
          label: LocaleKeys.Campus_Campus.tr(),
        ),
        NavigationDestination(
          icon: const Icon(Icons.person_outline),
          selectedIcon: const Icon(Icons.person),
          label: LocaleKeys.Me_Me.tr(),
        ),
      ],
      body: (_) => navigationShell,
      useDrawer: false,
      selectedIndex: navigationShell.currentIndex,
      onSelectedIndexChange: (index) => navigationShell.goBranch(index),
    );
  }
}
