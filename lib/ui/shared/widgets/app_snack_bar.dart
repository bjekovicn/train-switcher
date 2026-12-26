import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// The app's short notice at the bottom (a suggestion was sent, the tutorial will replay): a floating rounded card
/// with an icon. [show] puts it on the app's messenger, so it stays when the screen closes.
abstract final class AppSnackBar {
  static void show(ScaffoldMessengerState messenger, BuildContext context, String text, {IconData? icon}) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: context.colors.button,
          elevation: 6,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: context.colors.line),
          ),
          duration: const Duration(seconds: 3),
          content: Row(
            children: [
              Icon(icon ?? Icons.check_circle_rounded, color: context.colors.success, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(text, style: context.textTheme.bodyMedium?.copyWith(color: context.colors.text)),
              ),
            ],
          ),
        ),
      );
  }
}
