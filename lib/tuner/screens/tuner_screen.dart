import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../theme/fermata_colors.dart';
import '../../widgets/fermata_top_bar.dart';
import '../controller/tuner_controller.dart';
import '../models/tuning_status.dart';
import '../processing/tuner_stability_processor.dart';
import '../widgets/tuner_cents_meter.dart';

/// Afinador monofónico — captura só enquanto [TunerTabHost] mantém o utilizador nesta aba
/// e o utilizador inicia a escuta (ver [TunerController]).
class TunerScreen extends StatelessWidget {
  const TunerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const FermataTopBar(),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(24, 8, 24, 24 + bottomInset),
            child: Consumer<TunerController>(
              builder: (context, ctrl, _) {
                final s = ctrl.uiState;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'AFINAÇÃO',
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
                            'Afinador',
                            style: GoogleFonts.epilogue(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: FermataColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'REF. LÁ₄ 440 HZ',
                            style: GoogleFonts.workSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              letterSpacing: 1.5,
                              color: FermataColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (!s.platformSupported) ...[
                      _InfoCard(
                        child: Text(
                          'O afinador por microfone não está disponível nesta plataforma (ex.: web ou desktop não suportado).',
                          style: GoogleFonts.workSans(
                            fontSize: 14,
                            height: 1.4,
                            color: FermataColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ] else ...[
                      if (s.errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _InfoCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.errorMessage!,
                                  style: GoogleFonts.workSans(
                                    fontSize: 14,
                                    height: 1.4,
                                    color: FermataColors.onSurfaceVariant,
                                  ),
                                ),
                                if (s.status == TuningStatus.permissionDenied) ...[
                                  const SizedBox(height: 12),
                                  TextButton.icon(
                                    onPressed: openAppSettings,
                                    icon: Icon(
                                      Icons.settings_outlined,
                                      size: 18,
                                      color: FermataColors.primary,
                                    ),
                                    label: Text(
                                      'Abrir definições do sistema',
                                      style: GoogleFonts.workSans(
                                        fontWeight: FontWeight.w600,
                                        color: FermataColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
                        decoration: BoxDecoration(
                          color: FermataColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(32),
                        ),
                        child: Column(
                          children: [
                            Text(
                              s.noteNamePt,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.epilogue(
                                fontSize: 72,
                                fontWeight: FontWeight.w800,
                                height: 1,
                                color: FermataColors.onSurface,
                              ),
                            ),
                            if (s.octave != null)
                              Text(
                                'oitava ${s.octave}',
                                style: GoogleFonts.workSans(
                                  fontSize: 12,
                                  letterSpacing: 2,
                                  color: FermataColors.outline,
                                ),
                              ),
                            const SizedBox(height: 12),
                            Text(
                              s.detectedFrequencyHz != null
                                  ? '${s.detectedFrequencyHz!.toStringAsFixed(1)} Hz'
                                  : '— Hz',
                              style: GoogleFonts.workSans(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [FontFeature.tabularFigures()],
                                color: FermataColors.primary,
                              ),
                            ),
                            if (s.hasCoherentPitch && s.centsOffset != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  formatCentsForDisplay(s.centsOffset!),
                                  style: GoogleFonts.workSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    fontFeatures: const [FontFeature.tabularFigures()],
                                    color: FermataColors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                        decoration: BoxDecoration(
                          color: FermataColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(32),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TunerCentsMeter(
                              cents: s.centsOffset,
                              active: s.listening && s.hasCoherentPitch,
                            ),
                            const SizedBox(height: 18),
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                              decoration: BoxDecoration(
                                color: _statusBg(s.status),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                s.status.labelPt.toUpperCase(),
                                textAlign: TextAlign.center,
                                style: GoogleFonts.workSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.2,
                                  color: _statusFg(s.status),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: s.listening ? s.inputLevel.clamp(0.02, 1.0) : 0,
                                minHeight: 6,
                                backgroundColor: FermataColors.surfaceContainerHighest,
                                color: FermataColors.primaryContainer,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Nível de entrada',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.workSans(
                                fontSize: 10,
                                letterSpacing: 1,
                                color: FermataColors.outline,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: FilledButton(
                          onPressed: s.listening
                              ? () => ctrl.stopListening()
                              : () => ctrl.startListening(),
                          style: FilledButton.styleFrom(
                            backgroundColor:
                                s.listening ? FermataColors.secondary : FermataColors.primaryContainer,
                            foregroundColor:
                                s.listening ? FermataColors.onSecondary : FermataColors.onPrimaryContainer,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          child: Text(
                            s.listening ? 'PARAR ESCUTA' : 'INICIAR ESCUTA',
                            style: GoogleFonts.workSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  static Color _statusBg(TuningStatus st) {
    switch (st) {
      case TuningStatus.inTune:
        return FermataColors.secondaryContainer.withValues(alpha: 0.45);
      case TuningStatus.permissionDenied:
      case TuningStatus.unsupported:
        return FermataColors.surfaceContainerHighest;
      case TuningStatus.veryFlat:
      case TuningStatus.verySharp:
        return FermataColors.primaryContainer.withValues(alpha: 0.35);
      case TuningStatus.noSignal:
      case TuningStatus.noStablePitch:
        return FermataColors.surfaceContainer;
      case TuningStatus.flat:
      case TuningStatus.slightFlat:
      case TuningStatus.slightSharp:
      case TuningStatus.sharp:
        return FermataColors.surfaceContainer;
    }
  }

  static Color _statusFg(TuningStatus st) {
    switch (st) {
      case TuningStatus.inTune:
        return FermataColors.onSecondaryContainer;
      case TuningStatus.permissionDenied:
        return FermataColors.onSurfaceVariant;
      case TuningStatus.noSignal:
      case TuningStatus.noStablePitch:
      case TuningStatus.unsupported:
      case TuningStatus.veryFlat:
      case TuningStatus.flat:
      case TuningStatus.slightFlat:
      case TuningStatus.slightSharp:
      case TuningStatus.sharp:
      case TuningStatus.verySharp:
        return FermataColors.onSurface;
    }
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: FermataColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: FermataColors.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: child,
    );
  }
}
