import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/shared/widgets/buttons/big_button.dart';
import '/ui/shared/widgets/gifts/gift_list.dart';
import '/ui/shared/widgets/layout/panel_card.dart';

/// Before the tutorial ride, in portrait like the menus (Nick, 26.12.): what the game is about, what to do, the combo
/// and every gift in one scrolling column, then "Go". "Go" works only once the player has scrolled to the end (or
/// when everything fits on the screen); then the phone turns to landscape and the guided ride starts.
class TutorialIntro extends StatefulWidget {
  const TutorialIntro({required this.onGo, super.key});

  final VoidCallback onGo;

  @override
  State<TutorialIntro> createState() => _TutorialIntroState();
}

class _TutorialIntroState extends State<TutorialIntro> {
  final ScrollController _scroll = ScrollController();

  /// The end of the text has been on the screen.
  bool _read = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _check() {
    if (!_read && mounted && _scroll.hasClients && _scroll.position.pixels >= _scroll.position.maxScrollExtent - 12) {
      setState(() => _read = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.background,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              children: [
                Expanded(
                  child: NotificationListener<ScrollMetricsNotification>(
                    // the text can change its height after the first frame (fonts, a turned screen)
                    onNotification: (_) {
                      WidgetsBinding.instance.addPostFrameCallback((_) => _check());
                      return false;
                    },
                    child: SingleChildScrollView(
                      controller: _scroll,
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(context.l10n.infoTitle, style: context.textTheme.headlineSmall),
                          const SizedBox(height: 12),
                          PanelCard(title: context.l10n.infoGoalTitle, child: Text(context.l10n.infoGoal)),
                          PanelCard(title: context.l10n.introDoTitle, child: Text(context.l10n.infoControls)),
                          PanelCard(title: context.l10n.infoComboTitle, child: Text(context.l10n.infoCombo)),
                          PanelCard(title: context.l10n.infoGiftsTitle, child: const GiftList()),
                        ],
                      ),
                    ),
                  ),
                ),
                // "Go" always on screen, the text above scrolls
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _read ? context.l10n.introReady : context.l10n.introScroll,
                        textAlign: TextAlign.center,
                        style: context.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      BigButton(label: context.l10n.introGo, primary: true, busy: !_read, onPressed: widget.onGo),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
