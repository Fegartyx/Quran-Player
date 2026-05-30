import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../bloc/player/player_bloc.dart';
import '../pages/player_page.dart';

/// A persistent bottom bar shown on the catalogue screen whenever a track is
/// loaded. Tapping it opens the full [PlayerPage]; the play/pause button acts
/// inline. Hidden entirely when idle.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerBloc, PlayerState>(
      buildWhen: (a, b) =>
          a.surah != b.surah || a.status != b.status || a.isPlaying != b.isPlaying,
      builder: (context, state) {
        if (!state.hasTrack) return const SizedBox.shrink();
        final surah = state.surah!;

        return GestureDetector(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const PlayerPage()),
          ),
          child: Container(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.surfaceAlt,
              borderRadius: BorderRadius.circular(AppTheme.radius),
              border: Border.all(color: AppTheme.primary.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.primary, AppTheme.primaryDark],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.menu_book_rounded,
                      color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        surah.englishName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        state.reciter?.englishName ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                _MiniControl(state: state),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MiniControl extends StatelessWidget {
  const _MiniControl({required this.state});
  final PlayerState state;

  @override
  Widget build(BuildContext context) {
    if (state.status == PlaybackStatus.loading) {
      return const SizedBox(
        width: 28,
        height: 28,
        child: CircularProgressIndicator(strokeWidth: 2.4),
      );
    }
    return IconButton(
      icon: Icon(
        state.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
        size: 30,
        color: AppTheme.textPrimary,
      ),
      onPressed: () =>
          context.read<PlayerBloc>().add(const PlayerPlayPauseToggled()),
    );
  }
}
