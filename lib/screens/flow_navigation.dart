import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/decision_flow.dart';
import '../state/history_state.dart';
import '../state/nav_state.dart';
import '../widgets/dialogs.dart';
import '../widgets/screen_layout.dart';
import 'results_screen.dart';
import 'step1_screen.dart';

/// Name of the Results route, so Adjust & Re-rank can return to it.
const String resultsRouteName = 'results';

/// The Android Back button, the header arrow and the Home icon on Steps 1–3
/// all go through here.
///
/// - Normal flow: shows "Leave this decision?" (skipped when nothing has been
///   entered) and then goes to Home, discarding the draft.
/// - Adjust & Re-rank: the banner already says leaving keeps the original
///   result, so there is no dialog. The copy is dropped and [toHome] decides
///   whether to land on Results (back) or Home (home icon).
Future<void> leaveFlow(BuildContext context, {bool toHome = true}) async {
  final flow = context.read<DecisionFlow>();
  final navigator = Navigator.of(context);
  final nav = context.read<NavState>();

  if (flow.isAdjusting) {
    flow.cancelAdjust();
    if (toHome) {
      nav.select(NavTab.home);
      navigator.popUntil((route) => route.isFirst);
    } else {
      navigator.popUntil((route) => route.settings.name == resultsRouteName);
    }
    return;
  }

  if (flow.hasProgress) {
    final leave = await showLeaveDecisionDialog(context);
    if (!leave) return;
  }
  nav.select(NavTab.home);
  navigator.popUntil((route) => route.isFirst);
}

/// Back to the Home tab from Results, Details or a saved decision (nothing is lost).
void goHome(BuildContext context) {
  context.read<NavState>().select(NavTab.home);
  Navigator.of(context).popUntil((route) => route.isFirst);
}

/// Finishes Step 3 (or Step 2 when nothing new needs rating): computes the
/// ranking, saves it to History by decision id (so an adjusted decision updates
/// its entry, never duplicates it) and opens Results.
void finishAndShowResults(BuildContext context) {
  final flow = context.read<DecisionFlow>();
  flow.finish();
  context.read<HistoryState>().save(flow.decision);
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(settings: const RouteSettings(name: resultsRouteName), builder: (_) => const ResultsScreen()),
    (route) => route.isFirst,
  );
}

/// Starts a fresh decision and opens Step 1 (Home and the History empty state).
void startNewDecision(BuildContext context) {
  context.read<DecisionFlow>().start();
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const Step1Screen()));
}

/// Wraps Steps 1–3 so the Android Back button does what the header arrow does
/// (see [leaveFlow]) instead of silently closing the screen.
class FlowBackGuard extends StatelessWidget {
  const FlowBackGuard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) leaveFlow(context, toHome: false);
      },
      child: child,
    );
  }
}
