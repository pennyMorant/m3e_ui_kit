// The examples in the guide in docs/ for the wavy progress indicators, each
// between its [START name] and [END name], as in doc_snippets.dart
// (tools/check_docs.py keeps the guide word for word in step with them).
// doc_snippets_wavy_progress_test.dart renders every one.

import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

Widget linearWavyProgressSnippet(BuildContext context, double? downloaded) {
  // [START wavy_progress_linear]
  // downloaded: null until the size is known, then 0 to 1.
  if (downloaded == null) {
    return const M3ELinearWavyProgressIndicator.indeterminate(
      semanticLabel: 'Downloading',
    );
  }
  // Ease each step, as Compose's ProgressAnimationSpec does.
  return TweenAnimationBuilder<double>(
    tween: Tween(end: downloaded),
    duration: m3eReducedMotionOf(context)
        ? Duration.zero
        : M3EWavyProgressIndicatorDefaults.progressAnimationDuration,
    builder: (context, value, _) => M3ELinearWavyProgressIndicator(
      value: value,
      semanticLabel: 'Downloading',
    ),
  );
  // [END wavy_progress_linear]
}

Widget circularWavyProgressSnippet(double? synced) {
  // [START wavy_progress_circular]
  // synced: null while the count is unknown, then 0 to 1.
  return synced == null
      ? const M3ECircularWavyProgressIndicator.indeterminate(
          semanticLabel: 'Syncing',
        )
      : M3ECircularWavyProgressIndicator(
          value: synced,
          semanticLabel: 'Syncing',
        );
  // [END wavy_progress_circular]
}
