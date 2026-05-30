import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_player/presentation/widgets/player_progress_bar.dart';

void main() {
  testWidgets('PlayerProgressBar shows formatted times and fires onSeek',
      (tester) async {
    Duration? seekedTo;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PlayerProgressBar(
            position: const Duration(seconds: 30),
            duration: const Duration(minutes: 2),
            onSeek: (d) => seekedTo = d,
          ),
        ),
      ),
    );

    // Time labels render.
    expect(find.text('0:30'), findsOneWidget);
    expect(find.text('2:00'), findsOneWidget);

    // Dragging the slider commits a seek on release.
    await tester.drag(find.byType(Slider), const Offset(80, 0));
    await tester.pumpAndSettle();
    expect(seekedTo, isNotNull);
  });

  testWidgets('PlayerProgressBar disables slider when duration unknown',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PlayerProgressBar(
            position: Duration.zero,
            duration: Duration.zero,
            onSeek: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('--:--'), findsOneWidget);
    final slider = tester.widget<Slider>(find.byType(Slider));
    expect(slider.onChanged, isNull); // disabled
  });
}
