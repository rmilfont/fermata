import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../metronome/controller/metronome_controller.dart';
import '../metronome/engine/metronome_engine.dart';
import '../metronome/models/subdivision.dart';
import '../metronome/state/metronome_ui_state.dart';
import '../metronome/widgets/rhythm_icons/rhythm_notation_icon.dart';
import '../metronome/widgets/transient_message_listener.dart';
import '../services/metronome_settings.dart';
import '../theme/fermata_colors.dart';
import '../widgets/fermata_top_bar.dart';
import '../widgets/rhythm_selection_sheet.dart';

/// Altura mínima igual para os cards ACENTO e ESTUDO (scroll vertical = altura máxima infinita;
/// `IntrinsicHeight` + `Expanded` pode colapsar a ~34px e causar overflow).
const double _kAccentStudyCardMinHeight = 86;

/// Padding horizontal base; em ecrãs estreitos reduz um pouco.
double _metronomeHorizontalPadding(double width) =>
    (width * 0.055).clamp(16.0, 22.0);

class MetronomeScreen extends StatefulWidget {
  const MetronomeScreen({super.key});

  @override
  State<MetronomeScreen> createState() => _MetronomeScreenState();
}

class _MetronomeScreenState extends State<MetronomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(context.read<MetronomeController>().ensureAudioReady());
    });
  }

  Future<void> _openRhythmSheet(
    MetronomeController ctrl,
    Subdivision current,
    int beats,
  ) async {
    final result = await showRhythmSelectionSheet(
      context,
      initial: current,
      beatsPerBar: beats,
    );
    if (result != null && mounted) ctrl.setSubdivision(result);
  }

  void _showBpmInputDialog(
    BuildContext context,
    MetronomeController ctrl,
    int currentBpm,
  ) {
    final textController = TextEditingController(text: '$currentBpm');
    showDialog<void>(
      context: context,
      builder: (ctx) {
        void applyAndClose() {
          final parsed = int.tryParse(textController.text.trim());
          // Fechar a rota antes de notifyListeners: setBpm durante o diálogo
          // montado rebuilba o Provider por baixo da overlay e pode disparar
          // _dependents.isEmpty no InheritedElement.
          Navigator.of(ctx).pop();
          if (parsed != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ctrl.setBpm(parsed);
            });
          }
        }

        return AlertDialog(
          title: Text(
            'Definir BPM',
            style: GoogleFonts.epilogue(fontWeight: FontWeight.w700),
          ),
          content: TextField(
            controller: textController,
            keyboardType: TextInputType.number,
            autofocus: true,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 3,
            decoration: InputDecoration(
              hintText: '${MetronomeEngine.bpmMin}–${MetronomeEngine.bpmMax}',
              counterText: '',
            ),
            style: GoogleFonts.epilogue(
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
            onSubmitted: (_) => applyAndClose(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text('Cancelar', style: GoogleFonts.workSans()),
            ),
            FilledButton(
              onPressed: applyAndClose,
              child: Text(
                'OK',
                style: GoogleFonts.workSans(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    ).then((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        textController.dispose();
      });
    });
  }

  void _showStudyMinutesDialog(BuildContext context, int currentMinutes) {
    final textController = TextEditingController(
      text: currentMinutes > 0 ? '$currentMinutes' : '',
    );
    showDialog<void>(
      context: context,
      builder: (ctx) {
        void applyAndClose() {
          final raw = textController.text.trim();
          Navigator.of(ctx).pop();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted) return;
            final settings = context.read<MetronomeSettings>();
            if (raw.isEmpty) {
              settings.studyDurationMinutes = 0;
              return;
            }
            final parsed = int.tryParse(raw);
            if (parsed != null) {
              settings.studyDurationMinutes = parsed.clamp(0, 120);
            }
          });
        }

        return AlertDialog(
          title: Text(
            'Tempo de estudo',
            style: GoogleFonts.epilogue(fontWeight: FontWeight.w700),
          ),
          content: TextField(
            controller: textController,
            keyboardType: TextInputType.number,
            autofocus: true,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 3,
            decoration: InputDecoration(
              hintText: 'Minutos (0 = sem limite)',
              counterText: '',
              hintStyle: GoogleFonts.epilogue(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: FermataColors.onSurfaceVariant.withValues(alpha: 0.8),
              ),
            ),
            style: GoogleFonts.epilogue(
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
            onSubmitted: (_) => applyAndClose(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text('Cancelar', style: GoogleFonts.workSans()),
            ),
            FilledButton(
              onPressed: applyAndClose,
              child: Text(
                'OK',
                style: GoogleFonts.workSans(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    ).then((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        textController.dispose();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final ctrl = context.read<MetronomeController>();

    return TransientMessageListener(
      child: Column(
        children: [
          const FermataTopBar(),
          Expanded(
            child: Selector<MetronomeController, MetronomeUiState>(
              selector: (_, c) => c.uiState,
              builder: (context, s, _) {
                final marking = tempoMarkingForBpm(
                  s.bpm,
                ).trim().replaceAll(RegExp(r'\.+$'), '');
                final hPad = _metronomeHorizontalPadding(
                  MediaQuery.sizeOf(context).width,
                );
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        hPad,
                        4,
                        hPad,
                        12 + bottomInset,
                      ),
                      child: LayoutBuilder(
                        builder: (context, c) {
                          return SizedBox(
                            width: c.maxWidth,
                            height: c.maxHeight,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.topCenter,
                              child: SizedBox(
                                width: c.maxWidth,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text(
                                      'TEMPO ATUAL',
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.workSans(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                        letterSpacing: 2.5,
                                        color: FermataColors.onSurface
                                            .withValues(alpha: 0.4),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: () => _showBpmInputDialog(
                                          context,
                                          ctrl,
                                          s.bpm,
                                        ),
                                        borderRadius: BorderRadius.circular(18),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          child: Text(
                                            '${s.bpm}',
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.epilogue(
                                              fontSize: 96,
                                              fontWeight: FontWeight.w800,
                                              height: 1,
                                              letterSpacing: -3,
                                              color: FermataColors.onSurface,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Text(
                                      marking.toUpperCase(),
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.workSans(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 2.5,
                                        color: FermataColors.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        _RoundIconButton(
                                          icon: Icons.remove,
                                          onPressed: () =>
                                              ctrl.setBpm(s.bpm - 1),
                                        ),
                                        SizedBox(
                                          width: 128,
                                          child: Slider(
                                            value: s.bpm.toDouble().clamp(
                                              MetronomeEngine.bpmMin.toDouble(),
                                              MetronomeEngine.bpmMax.toDouble(),
                                            ),
                                            min: MetronomeEngine.bpmMin
                                                .toDouble(),
                                            max: MetronomeEngine.bpmMax
                                                .toDouble(),
                                            onChanged: (v) =>
                                                ctrl.setBpm(v.round()),
                                          ),
                                        ),
                                        _RoundIconButton(
                                          icon: Icons.add,
                                          onPressed: () =>
                                              ctrl.setBpm(s.bpm + 1),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 14),
                                    _BeatDotsVisualizer(
                                      beats: s.beats,
                                      activeBeat: s.activeBeat,
                                      playing: s.playing,
                                    ),
                                    const SizedBox(height: 18),
                                    SizedBox(
                                      width: double.infinity,
                                      child: _PrimaryClusterButton(
                                        background: s.playing
                                            ? FermataColors.secondary
                                            : FermataColors.primaryContainer,
                                        foreground: s.playing
                                            ? FermataColors.onSecondary
                                            : FermataColors.onPrimary,
                                        icon: s.playing
                                            ? Icons.pause_rounded
                                            : Icons.play_arrow_rounded,
                                        label: s.playing ? 'PARAR' : 'INICIAR',
                                        onTap: ctrl.togglePlaying,
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    IntrinsicHeight(
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Expanded(
                                            child: _BeatsCard(
                                              beats: s.beats,
                                              onIncrement: () =>
                                                  ctrl.adjustBeats(1),
                                              onDecrement: () =>
                                                  ctrl.adjustBeats(-1),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: _RhythmCard(
                                              subdivision: s.subdivision,
                                              onOpenSheet: () =>
                                                  _openRhythmSheet(
                                                    ctrl,
                                                    s.subdivision,
                                                    s.beats,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: _AccentCard(
                                            value: s.stressFirst,
                                            onChanged: ctrl.setStressFirst,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: _StudyTimerCard(
                                            studyConfiguredMinutes:
                                                s.studyConfiguredMinutes,
                                            remainingSeconds:
                                                s.studyRemainingSeconds,
                                            playing: s.playing,
                                            onTap: () =>
                                                _showStudyMinutesDialog(
                                                  context,
                                                  s.studyConfiguredMinutes,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    if (s.flashOn)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: ColoredBox(
                            color: Colors.white.withValues(alpha: 0.14),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Até 6 bolinhas por linha para evitar overflow em telas estreitas.
class _BeatDotsVisualizer extends StatelessWidget {
  const _BeatDotsVisualizer({
    required this.beats,
    required this.activeBeat,
    required this.playing,
  });

  final int beats;
  final int activeBeat;
  final bool playing;

  static const int _maxPerRow = 6;

  @override
  Widget build(BuildContext context) {
    final rows = <List<int>>[];
    for (var i = 0; i < beats; i += _maxPerRow) {
      final end = beats < i + _maxPerRow ? beats : i + _maxPerRow;
      rows.add([for (var j = i; j < end; j++) j]);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var r = 0; r < rows.length; r++)
          Padding(
            padding: EdgeInsets.only(top: r > 0 ? 6 : 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final i in rows[r])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: _BeatDot(on: playing && i == activeBeat),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _BeatDot extends StatelessWidget {
  const _BeatDot({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: on
            ? FermataColors.secondary
            : FermataColors.surfaceContainerHighest,
        boxShadow: on
            ? [
                BoxShadow(
                  color: FermataColors.secondary.withValues(alpha: 0.45),
                  blurRadius: 10,
                  spreadRadius: 0,
                ),
              ]
            : null,
        border: on
            ? Border.all(color: FermataColors.secondaryContainer, width: 3)
            : null,
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: FermataColors.surfaceContainer,
      shape: const CircleBorder(),
      elevation: 1,
      shadowColor: FermataColors.onSurface.withValues(alpha: 0.08),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(icon, size: 26, color: FermataColors.onSurface),
        ),
      ),
    );
  }
}

class _PrimaryClusterButton extends StatelessWidget {
  const _PrimaryClusterButton({
    required this.background,
    required this.foreground,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final Color background;
  final Color foreground;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(22),
      elevation: 5,
      shadowColor: background.withValues(alpha: 0.25),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Icon(icon, size: 34, color: foreground),
              const SizedBox(height: 6),
              Text(
                label,
                style: GoogleFonts.workSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                  color: foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BeatStepButton extends StatelessWidget {
  const _BeatStepButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 40,
          height: 30,
          child: Icon(icon, size: 22, color: FermataColors.primary),
        ),
      ),
    );
  }
}

class _BeatsCard extends StatelessWidget {
  const _BeatsCard({
    required this.beats,
    required this.onIncrement,
    required this.onDecrement,
  });

  final int beats;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    final caption = GoogleFonts.workSans(
      fontSize: 10,
      fontWeight: FontWeight.w600,
      letterSpacing: 2,
      color: FermataColors.onSurface.withValues(alpha: 0.5),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: FermataColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('BATIDAS', style: caption),
                Text(
                  '$beats',
                  style: GoogleFonts.epilogue(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    height: 1.12,
                  ),
                ),
              ],
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              _BeatStepButton(icon: Icons.add_rounded, onPressed: onIncrement),
              const SizedBox(height: 2),
              _BeatStepButton(
                icon: Icons.remove_rounded,
                onPressed: onDecrement,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RhythmCard extends StatelessWidget {
  const _RhythmCard({required this.subdivision, required this.onOpenSheet});

  final Subdivision subdivision;
  final VoidCallback onOpenSheet;

  @override
  Widget build(BuildContext context) {
    final caption = GoogleFonts.workSans(
      fontSize: 10,
      fontWeight: FontWeight.w600,
      letterSpacing: 2,
      color: FermataColors.onSurface.withValues(alpha: 0.5),
    );
    final title = GoogleFonts.workSans(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      color: FermataColors.onSurface,
    );

    return Material(
      color: FermataColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(26),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpenSheet,
        borderRadius: BorderRadius.circular(26),
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('RITMO', style: caption),
                      Text(
                        subdivision.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: title,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                RhythmNotationIcon(
                  subdivision: subdivision,
                  size: 30,
                  color: FermataColors.primary.withValues(alpha: 0.85),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AccentCard extends StatelessWidget {
  const _AccentCard({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final captionStyle = GoogleFonts.workSans(
      fontSize: 10,
      fontWeight: FontWeight.w600,
      letterSpacing: 2,
      color: FermataColors.onSurface.withValues(alpha: 0.5),
    );
    final titleStyle = GoogleFonts.workSans(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: value
          ? FermataColors.onSecondaryContainer
          : FermataColors.onSurface,
    );

    return Semantics(
      button: true,
      toggled: value,
      label: 'Acento no primeiro tempo',
      hint: value
          ? 'Ligado. Toque para desligar.'
          : 'Desligado. Toque para ligar.',
      child: Material(
        color: value
            ? FermataColors.secondaryContainer.withValues(alpha: 0.4)
            : FermataColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(26),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onChanged(!value),
          borderRadius: BorderRadius.circular(26),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: _kAccentStudyCardMinHeight,
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: value ? FermataColors.secondary : Colors.transparent,
                  width: 2,
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('ACENTO', style: captionStyle),
                        Text('Primeiro tempo', style: titleStyle),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.graphic_eq_rounded,
                    size: 22,
                    color: value
                        ? FermataColors.secondary.withValues(alpha: 0.95)
                        : FermataColors.onSurface.withValues(alpha: 0.22),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StudyTimerCard extends StatelessWidget {
  const _StudyTimerCard({
    required this.studyConfiguredMinutes,
    required this.remainingSeconds,
    required this.playing,
    required this.onTap,
  });

  final int studyConfiguredMinutes;
  final int? remainingSeconds;
  final bool playing;
  final VoidCallback onTap;

  static String _fmt(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final String subtitle;
    if (studyConfiguredMinutes <= 0) {
      subtitle = 'Definir';
    } else if (playing && remainingSeconds != null) {
      subtitle = _fmt(remainingSeconds!);
    } else {
      subtitle = 'Alvo ${_fmt(studyConfiguredMinutes * 60)}';
    }

    return Material(
      color: FermataColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(26),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: _kAccentStudyCardMinHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'ESTUDO',
                        style: GoogleFonts.workSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 2,
                          color: FermataColors.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.workSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.timer_outlined,
                  size: 22,
                  color: FermataColors.onSurface.withValues(alpha: 0.3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
