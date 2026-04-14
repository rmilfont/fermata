import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../screens/metronome_screen.dart';
import '../screens/settings_screen.dart';
import '../theme/fermata_colors.dart';
import 'tuner_tab_host.dart';

/// Shell principal: três áreas com [IndexedStack] (estado preservado) + [NavigationBar] M3.
class FermataShell extends StatefulWidget {
  const FermataShell({super.key});

  @override
  State<FermataShell> createState() => _FermataShellState();
}

class _FermataShellState extends State<FermataShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FermataColors.surface,
      body: IndexedStack(
        index: _index,
        sizing: StackFit.expand,
        children: [
          const MetronomeScreen(),
          TunerTabHost(active: _index == 1),
          const SettingsScreen(embeddedInTab: true),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        backgroundColor: FermataColors.surfaceContainerLow,
        indicatorColor: FermataColors.secondaryContainer.withValues(alpha: 0.55),
        surfaceTintColor: Colors.transparent,
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.workSans(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            letterSpacing: 0.2,
          );
        }),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.av_timer_outlined),
            selectedIcon: Icon(Icons.av_timer_rounded),
            label: 'Metrônomo',
          ),
          NavigationDestination(
            icon: Icon(Icons.graphic_eq_outlined),
            selectedIcon: Icon(Icons.graphic_eq_rounded),
            label: 'Afinador',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Ajustes',
          ),
        ],
      ),
    );
  }
}
