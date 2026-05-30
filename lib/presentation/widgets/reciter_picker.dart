import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../bloc/surah/surah_bloc.dart';

/// Bottom sheet for choosing the reciter ("artist"). Opening it as a modal
/// keeps the catalogue uncluttered while still letting search results be
/// filtered/played by a different voice.
class ReciterPicker extends StatelessWidget {
  const ReciterPicker({super.key});

  static Future<void> show(BuildContext context) {
    final bloc = context.read<SurahBloc>();
    return showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => BlocProvider.value(value: bloc, child: const ReciterPicker()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurahBloc, SurahState>(
      builder: (context, state) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceAlt,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Choose reciter',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: state.reciters.length,
                  itemBuilder: (context, i) {
                    final r = state.reciters[i];
                    final selected = r == state.selectedReciter;
                    return ListTile(
                      title: Text(r.englishName),
                      subtitle: Text(r.name,
                          style: const TextStyle(color: AppTheme.textSecondary)),
                      trailing: selected
                          ? const Icon(Icons.check_circle,
                              color: AppTheme.primary)
                          : null,
                      onTap: () {
                        context
                            .read<SurahBloc>()
                            .add(SurahReciterSelected(r));
                        Navigator.of(context).pop();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
