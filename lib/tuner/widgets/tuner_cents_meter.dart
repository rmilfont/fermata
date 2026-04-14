import 'package:flutter/material.dart';

import '../../theme/fermata_colors.dart';

/// Escala visual −50 … +50 cents com marca central “afinado”.
class TunerCentsMeter extends StatelessWidget {
  const TunerCentsMeter({
    super.key,
    required this.cents,
    required this.active,
  });

  /// Desvio em cents; null = sem dados.
  final double? cents;
  final bool active;

  static const double range = 50;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final t = active && cents != null && !cents!.isNaN
            ? (cents!.clamp(-range, range) + range) / (2 * range)
            : 0.5;
        final knobLeft = (t * w - 5).clamp(0.0, w > 10 ? w - 10 : 0.0);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'DESVIO (CENTS)',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    letterSpacing: 2,
                    color: FermataColors.onSurface.withValues(alpha: 0.45),
                  ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 10,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: FermataColors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment.center,
                      child: Container(
                        width: 3,
                        height: 18,
                        decoration: BoxDecoration(
                          color: FermataColors.secondary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: knobLeft,
                    top: -3,
                    child: Container(
                      width: 10,
                      height: 16,
                      decoration: BoxDecoration(
                        color: active && cents != null
                            ? FermataColors.primary
                            : FermataColors.outline.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(3),
                        boxShadow: active && cents != null
                            ? [
                                BoxShadow(
                                  color: FermataColors.primary.withValues(alpha: 0.35),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '−50',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: FermataColors.outline,
                        fontSize: 9,
                      ),
                ),
                Text(
                  '0',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: FermataColors.secondary,
                        fontWeight: FontWeight.w700,
                        fontSize: 9,
                      ),
                ),
                Text(
                  '+50',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: FermataColors.outline,
                        fontSize: 9,
                      ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
