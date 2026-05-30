import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../bloc/player/player_bloc.dart';
import '../bloc/surah/surah_bloc.dart';
import '../widgets/mini_player.dart';
import '../widgets/reciter_picker.dart';
import '../widgets/search_field.dart';
import '../widgets/surah_tile.dart';
import 'player_page.dart';

/// Home screen: searchable list of surahs, a reciter selector, and a docked
/// mini-player. Selecting a surah starts playback and opens the full player.
class CataloguePage extends StatelessWidget {
  const CataloguePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _Header(),
            Expanded(child: _Body()),
            const MiniPlayer(),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Murottal',
                        style: TextStyle(
                            fontSize: 26, fontWeight: FontWeight.w800)),
                    Text('Listen to the Holy Quran',
                        style: TextStyle(color: AppTheme.textSecondary)),
                  ],
                ),
              ),
              _ReciterChip(),
            ],
          ),
          const SizedBox(height: 16),
          SearchField(
            onChanged: (q) =>
                context.read<SurahBloc>().add(SurahSearchChanged(q)),
          ),
        ],
      ),
    );
  }
}

/// Compact button in the header that opens the reciter picker.
class _ReciterChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurahBloc, SurahState>(
      buildWhen: (a, b) => a.selectedReciter != b.selectedReciter,
      builder: (context, state) {
        final name = state.selectedReciter?.englishName ?? '—';
        return GestureDetector(
          onTap: () => ReciterPicker.show(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.record_voice_over,
                    size: 16, color: AppTheme.accent),
                const SizedBox(width: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 90),
                  child: Text(name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13)),
                ),
                const Icon(Icons.expand_more, size: 18),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Body extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurahBloc, SurahState>(
      builder: (context, state) {
        switch (state.status) {
          case SurahStatus.initial:
          case SurahStatus.loading:
            return const Center(child: CircularProgressIndicator());

          case SurahStatus.failure:
            return _ErrorView(
              message: state.errorMessage ?? 'Something went wrong.',
              onRetry: () =>
                  context.read<SurahBloc>().add(const SurahStarted()),
            );

          case SurahStatus.success:
            if (state.filteredSurahs.isEmpty) {
              return const Center(
                child: Text('No surahs match your search.',
                    style: TextStyle(color: AppTheme.textSecondary)),
              );
            }
            return _SurahList(state: state);
        }
      },
    );
  }
}

class _SurahList extends StatelessWidget {
  const _SurahList({required this.state});
  final SurahState state;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerBloc, PlayerState>(
      buildWhen: (a, b) => a.surah != b.surah,
      builder: (context, playerState) {
        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          itemCount: state.filteredSurahs.length,
          separatorBuilder: (_, __) => Divider(
            height: 1,
            color: AppTheme.surface,
            indent: 60,
          ),
          itemBuilder: (context, i) {
            final surah = state.filteredSurahs[i];
            return SurahTile(
              surah: surah,
              isPlaying: playerState.surah == surah,
              onTap: () {
                final reciter = state.selectedReciter;
                if (reciter == null) return;
                context.read<PlayerBloc>().add(
                      PlayerSurahSelected(surah: surah, reciter: reciter),
                    );
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PlayerPage()),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: AppTheme.textSecondary),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
