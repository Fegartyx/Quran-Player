import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'data/datasources/audio_handler.dart';
import 'data/datasources/quran_remote_data_source.dart';
import 'data/repositories/quran_repository.dart';
import 'presentation/bloc/player/player_bloc.dart';
import 'presentation/bloc/surah/surah_bloc.dart';
import 'presentation/pages/catalogue_page.dart';

void main() {
  runApp(const QuranPlayerApp());
}

/// Composition root.
///
/// Dependencies are constructed once here and injected via providers. We keep
/// the wiring deliberately manual (no service-locator package) so the object
/// graph is obvious at a glance:
///
///   RemoteDataSource ─┐
///                     ├─> Repository ─> SurahBloc
///   AudioHandler ─────────────────────> PlayerBloc
class QuranPlayerApp extends StatelessWidget {
  const QuranPlayerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = QuranRepository(QuranRemoteDataSource());

    return RepositoryProvider.value(
      value: repository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => SurahBloc(repository)..add(const SurahStarted()),
          ),
          BlocProvider(
            create: (_) => PlayerBloc(JustAudioHandler()),
          ),
        ],
        child: MaterialApp(
          title: 'Quran Player',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          home: const CataloguePage(),
        ),
      ),
    );
  }
}
