import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../bloc/player/player_bloc.dart';
import '../widgets/player_progress_bar.dart';

/// Full-screen "now playing" view: artwork placeholder, surah/reciter labels,
/// the seekable progress bar, and transport controls.
class PlayerPage extends StatelessWidget {
  const PlayerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF13322A), AppTheme.background],
          ),
        ),
        child: SafeArea(
          child: BlocBuilder<PlayerBloc, PlayerState>(
            builder: (context, state) {
              if (!state.hasTrack) {
                return const Center(child: Text('Nothing playing'));
              }
              return Column(
                children: [
                  _TopBar(),
                  const Spacer(),
                  _Artwork(active: state.isPlaying),
                  const SizedBox(height: 36),
                  _Labels(
                    title: state.surah!.englishName,
                    subtitle:
                        '${state.surah!.name}  ·  ${state.reciter?.englishName ?? ''}',
                  ),
                  const Spacer(),
                  if (state.status == PlaybackStatus.error)
                    _ErrorBanner(message: state.errorMessage ?? 'Playback error')
                  else
                    Padding(
                      padding: AppTheme.pagePadding,
                      child: PlayerProgressBar(
                        position: state.position,
                        duration: state.duration,
                        onSeek: (pos) =>
                            context.read<PlayerBloc>().add(PlayerSeeked(pos)),
                      ),
                    ),
                  const SizedBox(height: 12),
                  _Controls(state: state),
                  const SizedBox(height: 40),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_down, size: 30),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const Spacer(),
          const Text('NOW PLAYING',
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 2,
                color: AppTheme.textSecondary,
              )),
          const Spacer(),
          const SizedBox(width: 48),
        ],
      ),
    );
  }
}

/// Decorative artwork. Without real cover art we render an animated emblem so
/// the screen still feels alive; it gently pulses while playing.
class _Artwork extends StatelessWidget {
  const _Artwork({required this.active});
  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: active ? 1.0 : 0.94,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
      child: Container(
        width: 240,
        height: 240,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.primary, AppTheme.primaryDark],
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withValues(alpha: 0.35),
              blurRadius: 40,
              spreadRadius: 4,
            ),
          ],
        ),
        child: const Icon(Icons.menu_book_rounded, size: 96, color: Colors.white),
      ),
    );
  }
}

class _Labels extends StatelessWidget {
  const _Labels({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(subtitle,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
      ],
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.state});
  final PlayerState state;

  @override
  Widget build(BuildContext context) {
    final isLoading = state.status == PlaybackStatus.loading;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          iconSize: 30,
          icon: const Icon(Icons.replay_10),
          onPressed: () => _seekRelative(context, const Duration(seconds: -10)),
        ),
        const SizedBox(width: 24),
        Container(
          width: 72,
          height: 72,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [AppTheme.primary, AppTheme.primaryDark],
            ),
          ),
          child: isLoading
              ? const Padding(
                  padding: EdgeInsets.all(22),
                  child: CircularProgressIndicator(
                      strokeWidth: 2.6, color: Colors.white),
                )
              : IconButton(
                  iconSize: 38,
                  color: Colors.white,
                  icon: Icon(state.isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded),
                  onPressed: () => context
                      .read<PlayerBloc>()
                      .add(const PlayerPlayPauseToggled()),
                ),
        ),
        const SizedBox(width: 24),
        IconButton(
          iconSize: 30,
          icon: const Icon(Icons.forward_10),
          onPressed: () => _seekRelative(context, const Duration(seconds: 10)),
        ),
      ],
    );
  }

  /// Convenience skip — computes an absolute target, clamped to track bounds.
  void _seekRelative(BuildContext context, Duration delta) {
    final target = state.position + delta;
    final clamped = Duration(
      milliseconds:
          target.inMilliseconds.clamp(0, state.duration.inMilliseconds),
    );
    context.read<PlayerBloc>().add(PlayerSeeked(clamped));
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppTheme.pagePadding,
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppTheme.accent),
      ),
    );
  }
}
