import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/core/l10n/failure_message.dart';
import '/ui/shared/widgets/big_button.dart';
import '/ui/shared/widgets/page_frame.dart';
import '/ui/shared/widgets/panel_card.dart';
import '/ui/suggestions/state/suggestion/suggestion_cubit.dart';
import '/ui/suggestions/state/suggestion/suggestion_state.dart';

/// A text field and a Send button; a thank-you after it is sent.
class SuggestionsView extends StatefulWidget {
  const SuggestionsView({super.key});

  @override
  State<SuggestionsView> createState() => _SuggestionsViewState();
}

class _SuggestionsViewState extends State<SuggestionsView> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    FocusScope.of(context).unfocus();
    context.read<SuggestionCubit>().send(_text.text, Localizations.localeOf(context).languageCode);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SuggestionCubit, SuggestionState>(
      listener: (context, s) {
        if (s.status == SuggestionStatus.sent) {
          _text.clear();
        }
      },
      builder: (context, s) => PageFrame(
        title: context.l10n.suggestTitle,
        children: [
          PanelCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.suggestText, style: context.textTheme.bodyMedium),
                const SizedBox(height: 10),
                TextField(
                  controller: _text,
                  minLines: 3,
                  maxLines: 6,
                  maxLength: 1000,
                  enabled: !s.isSending,
                  textCapitalization: TextCapitalization.sentences,
                  style: context.textTheme.bodyMedium,
                  cursorColor: context.colors.accent,
                  decoration: InputDecoration(
                    hintText: context.l10n.suggestHint,
                    hintStyle: context.textTheme.bodyMedium?.copyWith(color: context.colors.textMuted),
                    filled: true,
                    fillColor: context.colors.button,
                    counterStyle: context.textTheme.labelSmall?.copyWith(color: context.colors.textMuted),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: context.colors.line),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: context.colors.line),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: context.colors.accent, width: 2),
                    ),
                  ),
                ),
                if (s.status == SuggestionStatus.sent)
                  Text(
                    context.l10n.suggestSent,
                    style: context.textTheme.bodyMedium?.copyWith(color: context.colors.success),
                  ),
                if (s.status == SuggestionStatus.failed && s.failure != null)
                  Text(
                    s.failure!.message(context.l10n),
                    style: context.textTheme.bodyMedium?.copyWith(color: context.colors.danger),
                  ),
                const SizedBox(height: 10),
                BigButton(
                  label: s.isSending ? context.l10n.suggestSending : context.l10n.suggestSend,
                  primary: true,
                  onPressed: _send,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
