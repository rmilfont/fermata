import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../services/metronome_settings.dart';
import '../theme/fermata_colors.dart';
import '../widgets/fermata_top_bar.dart';

class SoundPreset {
  const SoundPreset({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;
}

const _presets = [
  SoundPreset(
    title: 'Clique clássico',
    subtitle: 'Mecânico',
    icon: Icons.tune,
  ),
  SoundPreset(
    title: 'Bloco de madeira',
    subtitle: 'Tom orgânico',
    icon: Icons.brush_outlined,
  ),
  SoundPreset(
    title: 'Eletrônico',
    subtitle: 'Onda senoidal',
    icon: Icons.waves,
  ),
  SoundPreset(
    title: 'Batida vocal',
    subtitle: 'Contagem humana',
    icon: Icons.spatial_audio_outlined,
  ),
];

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, this.embeddedInTab = false});

  /// Na shell com [NavigationBar], sem botão voltar.
  final bool embeddedInTab;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: FermataColors.surface,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FermataTopBar(
            leading: embeddedInTab
                ? null
                : IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                      color: FermataColors.onSurface.withValues(alpha: 0.65),
                    ),
                    tooltip: 'Voltar',
                  ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(24, 8, 24, 28 + bottomInset),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                Text(
                  'ESTÚDIO',
                  style: GoogleFonts.workSans(
                    fontSize: 56,
                    fontWeight: FontWeight.w200,
                    height: 0.9,
                    letterSpacing: -1,
                    color: FermataColors.onSurface.withValues(alpha: 0.1),
                  ),
                ),
                Transform.translate(
                  offset: const Offset(0, -28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Configurações',
                        style: GoogleFonts.epilogue(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: FermataColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'PERSONALIZE SEU AMBIENTE RÍTMICO',
                        style: GoogleFonts.workSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 2,
                          color: FermataColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'PERFIL DE SOM',
                      style: GoogleFonts.workSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: FermataColors.primary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '4 PREDEFINIÇÕES',
                      style: GoogleFonts.workSans(
                        fontSize: 11,
                        letterSpacing: 1.5,
                        color: FermataColors.outline,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Selector<MetronomeSettings, int>(
                  selector: (_, s) => s.soundPresetIndex,
                  builder: (context, presetIndex, _) {
                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.35,
                      children: List.generate(_presets.length, (i) {
                        final p = _presets[i];
                        final selected = i == presetIndex;
                        return _SoundCard(
                          preset: p,
                          selected: selected,
                          onTap: () => context.read<MetronomeSettings>().soundPresetIndex = i,
                        );
                      }),
                    );
                  },
                ),
                const SizedBox(height: 28),
                Text(
                  'VOLUME DOS CLIQUES',
                  style: GoogleFonts.workSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: FermataColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Selector<MetronomeSettings, double>(
                  selector: (_, s) => s.clickVolume,
                  builder: (context, vol, _) {
                    final settings = context.read<MetronomeSettings>();
                    return Container(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
                      decoration: BoxDecoration(
                        color: FermataColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(32),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.volume_off_outlined,
                                size: 22,
                                color: FermataColors.outline,
                              ),
                              Expanded(
                                child: SliderTheme(
                                  data: SliderTheme.of(context).copyWith(
                                    activeTrackColor: FermataColors.primary,
                                    inactiveTrackColor:
                                        FermataColors.outline.withValues(alpha: 0.22),
                                    thumbColor: FermataColors.primary,
                                    overlayColor:
                                        FermataColors.primary.withValues(alpha: 0.14),
                                  ),
                                  child: Slider(
                                    value: vol,
                                    min: 0,
                                    max: 1,
                                    divisions: 20,
                                    onChanged: (v) => settings.clickVolume = v,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.volume_up_rounded,
                                size: 24,
                                color: FermataColors.primary,
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 4, top: 4),
                            child: Text(
                              vol <= 0.001
                                  ? 'SILÊNCIO — flash e vibração continuam se ligados'
                                  : '${(vol * 100).round()}% DO NÍVEL BASE DO PERFIL',
                              style: GoogleFonts.workSans(
                                fontSize: 10,
                                letterSpacing: 0.8,
                                height: 1.35,
                                color: FermataColors.outline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 28),
                Text(
                  'SINAIS VISUAIS',
                  style: GoogleFonts.workSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: FermataColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Selector<MetronomeSettings, (bool, bool)>(
                  selector: (_, s) => (s.flashOnBeat, s.hapticPulse),
                  builder: (context, toggles, _) {
                    final (flashOn, hapticOn) = toggles;
                    return Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: FermataColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(32),
                      ),
                      child: Column(
                        children: [
                          _SettingsToggleRow(
                            icon: Icons.flare_outlined,
                            title: 'Flash na batida',
                            subtitle: 'PULSO NAS BORDAS DA TELA',
                            value: flashOn,
                            onChanged: (v) => context.read<MetronomeSettings>().flashOnBeat = v,
                          ),
                          const SizedBox(height: 20),
                          _SettingsToggleRow(
                            icon: Icons.vibration,
                            title: 'Vibração háptica',
                            subtitle: 'TOQUE NAS SUBDIVISÕES',
                            value: hapticOn,
                            onChanged: (v) => context.read<MetronomeSettings>().hapticPulse = v,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        ],
      ),
    );
  }
}

class _SoundCard extends StatelessWidget {
  const _SoundCard({
    required this.preset,
    required this.selected,
    required this.onTap,
  });

  final SoundPreset preset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected ? FermataColors.secondaryContainer : FermataColors.surfaceContainerLow;
    final fg = selected ? FermataColors.onSecondaryContainer : FermataColors.onSurface;
    final subFg = selected
        ? FermataColors.onSecondaryContainer.withValues(alpha: 0.7)
        : FermataColors.outline;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(preset.icon, color: fg, size: 26),
              const Spacer(),
              Text(
                preset.title.toUpperCase(),
                style: GoogleFonts.workSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                preset.subtitle.toUpperCase(),
                style: GoogleFonts.workSans(
                  fontSize: 9,
                  letterSpacing: 1.2,
                  color: subFg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsToggleRow extends StatelessWidget {
  const _SettingsToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: FermataColors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: FermataColors.primary),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.toUpperCase(),
                style: GoogleFonts.workSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
              Text(
                subtitle,
                style: GoogleFonts.workSans(
                  fontSize: 9,
                  letterSpacing: 1.2,
                  color: FermataColors.outline,
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: FermataColors.onSecondary,
          activeTrackColor: FermataColors.secondary.withValues(alpha: 0.55),
        ),
      ],
    );
  }
}
