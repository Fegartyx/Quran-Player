import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';

/// The progress bar + seek slider for the player.
///
/// Seeking has a subtle UX trap: while the user is dragging, the player keeps
/// emitting its *own* position, which would yank the thumb back under the
/// finger. We solve this by holding a local "drag value" in state and ignoring
/// incoming positions until the drag ends — only then do we commit the seek.
class PlayerProgressBar extends StatefulWidget {
  const PlayerProgressBar({
    super.key,
    required this.position,
    required this.duration,
    required this.onSeek,
  });

  final Duration position;
  final Duration duration;

  /// Called once, when the user releases the slider, with the target position.
  final ValueChanged<Duration> onSeek;

  @override
  State<PlayerProgressBar> createState() => _PlayerProgressBarState();
}

class _PlayerProgressBarState extends State<PlayerProgressBar> {
  /// Non-null only while the user is actively dragging.
  double? _dragValue;

  @override
  Widget build(BuildContext context) {
    final totalMs = widget.duration.inMilliseconds;
    final hasDuration = totalMs > 0;

    // The value shown: the drag value if dragging, otherwise the live position
    // (clamped so a slightly-overrun position can't break the slider).
    final liveMs =
        widget.position.inMilliseconds.clamp(0, hasDuration ? totalMs : 1);
    final value = _dragValue ?? liveMs.toDouble();
    final max = hasDuration ? totalMs.toDouble() : 1.0;

    // What the left-hand time label should read.
    final shownPosition = Duration(milliseconds: value.round());

    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context),
          child: Slider(
            min: 0,
            max: max,
            value: value.clamp(0, max),
            onChanged: hasDuration
                ? (v) => setState(() => _dragValue = v)
                : null,
            onChangeEnd: hasDuration
                ? (v) {
                    widget.onSeek(Duration(milliseconds: v.round()));
                    setState(() => _dragValue = null);
                  }
                : null,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                Formatters.duration(shownPosition),
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                hasDuration ? Formatters.duration(widget.duration) : '--:--',
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
