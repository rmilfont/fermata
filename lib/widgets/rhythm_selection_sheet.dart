import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../metronome/widgets/rhythm_icons/rhythm_notation_icon.dart';
import '../models/subdivision.dart';
import '../theme/fermata_colors.dart';

Future<Subdivision?> showRhythmSelectionSheet(
  BuildContext context, {
  required Subdivision initial,
  required int beatsPerBar,
}) {
  return showModalBottomSheet<Subdivision>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: FermataColors.onSurface.withValues(alpha: 0.2),
    builder: (ctx) => _RhythmSheetBody(
      initial: initial,
      beatsPerBar: beatsPerBar,
    ),
  );
}

/// Fração de compasso coerente com batidas e subdivisão (ex.: 4/4, 8/8, 12/12, 16/16).
String _rhythmFractionLabel(Subdivision subdivision, int beatsPerBar) {
  switch (subdivision) {
    case Subdivision.quarter:
      return '$beatsPerBar/4';
    case Subdivision.eighths:
      return '${beatsPerBar * 2}/8';
    case Subdivision.triplets:
      return '${beatsPerBar * 3}/12';
    case Subdivision.sixteenths:
      return '${beatsPerBar * 4}/16';
  }
}

class _RhythmSheetBody extends StatefulWidget {
  const _RhythmSheetBody({
    required this.initial,
    required this.beatsPerBar,
  });

  final Subdivision initial;
  final int beatsPerBar;

  @override
  State<_RhythmSheetBody> createState() => _RhythmSheetBodyState();
}

class _RhythmSheetBodyState extends State<_RhythmSheetBody> {
  bool _precachedIcons = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precachedIcons) {
      _precachedIcons = true;
      unawaited(RhythmNotationIcon.precacheAll(context));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Container(
      decoration: BoxDecoration(
        color: FermataColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: FermataColors.ambientFloat,
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: bottom + 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),
            Center(
              child: Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: FermataColors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 20, 32, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Subdivisões',
                          style: GoogleFonts.epilogue(
                            fontSize: 28,
                            fontWeight: FontWeight.w600,
                            color: FermataColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ESCOLHA O PADRÃO RÍTMICO',
                          style: GoogleFonts.workSans(
                            fontSize: 10,
                            fontWeight: FontWeight.w200,
                            letterSpacing: 2,
                            color: FermataColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: FermataColors.primaryContainer.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      _rhythmFractionLabel(widget.initial, widget.beatsPerBar),
                      style: GoogleFonts.workSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: FermataColors.primary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.15,
                children: Subdivision.values.map((s) {
                  final on = widget.initial == s;
                  return _RhythmTile(
                    subdivision: s,
                    selected: on,
                    onTap: () => Navigator.of(context).pop(s),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _RhythmTile extends StatelessWidget {
  const _RhythmTile({
    required this.subdivision,
    required this.selected,
    required this.onTap,
  });

  final Subdivision subdivision;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected ? FermataColors.secondaryContainer : FermataColors.surfaceContainerLow;
    final fg = selected ? FermataColors.onSecondaryContainer : FermataColors.onSurfaceVariant;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: selected ? Border.all(color: FermataColors.secondary, width: 2) : null,
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RhythmNotationIcon(
                subdivision: subdivision,
                size: 40,
                color: fg,
                selected: selected,
              ),
              const SizedBox(height: 12),
              Text(
                subdivision.label.toUpperCase(),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.workSans(
                  fontSize: 9,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w200,
                  letterSpacing: 1.1,
                  height: 1.2,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
