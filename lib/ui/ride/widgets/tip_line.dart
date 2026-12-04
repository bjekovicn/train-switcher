import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// A one-line tip that slides in under the effect chips and fades out after 2.6 s. A new [key] plays it again.
class TipLine extends StatelessWidget {
  const TipLine({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 2600),
        builder: (context, k, child) {
          final double opacity = k < 0.1 ? k / 0.1 : (k > 0.85 ? (1 - k) / 0.15 : 1);
          return Opacity(
            opacity: opacity.clamp(0, 1),
            child: Transform.translate(offset: Offset(0, k < 0.1 ? -6 * (1 - k / 0.1) : 0), child: child),
          );
        },
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 440),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: context.colors.panel.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(text, textAlign: TextAlign.center, style: context.textTheme.bodyMedium),
          ),
        ),
      ),
    );
  }
}
