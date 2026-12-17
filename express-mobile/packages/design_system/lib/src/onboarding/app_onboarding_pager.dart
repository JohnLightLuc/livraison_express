import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../atoms/app_button.dart';
import '../atoms/app_button_variant.dart';
import '../context/app_context_x.dart';
import '../haptics/app_haptics.dart';
import '../motion/app_motion_x.dart';
import '../tokens/app_curves.dart';
import '../tokens/app_durations.dart';
import '../tokens/app_spacing.dart';
import 'app_journey_tracker.dart';
import 'app_morph_glyph.dart';
import 'app_onboarding_slide.dart';
import 'map_backdrop_painter.dart';

/// Introduction en pages : défilement vertical, pictogramme qui se transforme,
/// décor sur trois plans, texte qui défile et fond qui change de teinte.
class AppOnboardingPager extends HookWidget {
  /// Crée l'introduction ; [onFinished] est appelé par « Commencer » et « Passer ».
  const AppOnboardingPager({
    required this.slides,
    required this.skipLabel,
    required this.nextLabel,
    required this.startLabel,
    required this.onFinished,
    super.key,
  });

  /// Pages de l'introduction.
  final List<AppOnboardingSlide> slides;

  /// Libellé de « Passer ».
  final String skipLabel;

  /// Libellé de « Suivant ».
  final String nextLabel;

  /// Libellé du bouton de la dernière page.
  final String startLabel;

  /// Appelé quand l'introduction se termine.
  final VoidCallback onFinished;

  static const double _sceneFlex = 11;
  static const double _textFlex = 7;
  static const double _glyphInset = 88;
  static const double _textShift = 0.1;

  @override
  Widget build(BuildContext context) {
    final controller = usePageController();
    final tokens = context.tokens;
    final height = MediaQuery.sizeOf(context).height;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final page = controller.hasClients ? (controller.page ?? 0.0) : 0.0;
        final low = page.floor().clamp(0, slides.length - 1);
        final high = page.ceil().clamp(0, slides.length - 1);
        final tint = Color.lerp(
          slides[low].tint,
          slides[high].tint,
          page - page.floor(),
        );
        final last = page.round() >= slides.length - 1;
        return ColoredBox(
          color: tint ?? tokens.surface100,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: MapBackdropPainter(
                    page: page,
                    road: tokens.surface200.withValues(alpha: 0.8),
                    casing: tokens.brand.withValues(alpha: 0.08),
                    water: tokens.info.withValues(alpha: 0.18),
                    park: tokens.brand.withValues(alpha: 0.1),
                    route: tokens.accent,
                    fade: tint ?? tokens.surface100,
                  ),
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    SizedBox(
                      height: 56,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: AnimatedOpacity(
                          duration: context.motion(AppDurations.fast),
                          opacity: last ? 0 : 1,
                          child: TextButton(
                            onPressed: last ? null : onFinished,
                            child: Text(
                              skipLabel,
                              style: context.text.label.copyWith(
                                color: tokens.inkMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Column(
                              children: [
                                Expanded(
                                  flex: _sceneFlex.round(),
                                  child: Padding(
                                    padding: const EdgeInsets.all(_glyphInset),
                                    child: AppMorphGlyph(
                                      shapes: [for (final s in slides) s.glyph],
                                      page: page,
                                    ),
                                  ),
                                ),
                                const Spacer(flex: 7),
                              ],
                            ),
                          ),
                          PageView.builder(
                            controller: controller,
                            scrollDirection: Axis.vertical,
                            itemCount: slides.length,
                            onPageChanged: (_) => AppHaptics.select(),
                            itemBuilder: (context, i) {
                              final delta = i - page;
                              return Column(
                                children: [
                                  const Spacer(flex: 11),
                                  Expanded(
                                    flex: _textFlex.round(),
                                    child: Opacity(
                                      opacity: (1 - delta.abs() * 1.3).clamp(
                                        0.0,
                                        1.0,
                                      ),
                                      child: Transform.translate(
                                        offset: Offset(
                                          0,
                                          delta * height * _textShift,
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            AppSpacing.gutter,
                                            AppSpacing.s5,
                                            AppSpacing.gutter,
                                            0,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                slides[i].title,
                                                style: context.text.display,
                                              ),
                                              const SizedBox(
                                                height: AppSpacing.s3,
                                              ),
                                              Text(
                                                slides[i].body,
                                                style: context.text.bodyMuted,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                          Positioned(
                            right: AppSpacing.gutter,
                            top: 0,
                            bottom: 0,
                            child: Center(
                              child: AppJourneyTracker(
                                count: slides.length,
                                page: page,
                              ),
                            ),
                          ),
                          Positioned(
                            left: AppSpacing.gutter,
                            right: AppSpacing.gutter,
                            bottom: AppSpacing.s4,
                            child: Row(
                              children: [
                                const Spacer(),
                                AppButton(
                                  label: last ? startLabel : nextLabel,
                                  expanded: false,
                                  variant: last
                                      ? AppButtonVariant.accent
                                      : AppButtonVariant.primary,
                                  onPressed: () {
                                    if (last) {
                                      onFinished();
                                    } else {
                                      controller.nextPage(
                                        duration: context.motion(
                                          AppDurations.page,
                                        ),
                                        curve: AppCurves.emphasized,
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
