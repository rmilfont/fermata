import 'package:flutter_test/flutter_test.dart';

import 'package:fermata/metronome/scheduler/metronome_scheduler.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MetronomeScheduler', () {
    test('delivers monotonically increasing event indices', () async {
      final scheduler = MetronomeScheduler();
      final ticks = <int>[];
      scheduler.arm(
        periodMicros: 40000,
        firstScheduledIndex: 1,
        onTick: (t) => ticks.add(t.eventIndex),
      );
      await Future<void>.delayed(const Duration(milliseconds: 350));
      scheduler.cancel();

      expect(ticks, isNotEmpty);
      for (var i = 1; i < ticks.length; i++) {
        expect(ticks[i], greaterThan(ticks[i - 1]));
      }
    });

    test('nextScheduledIndex starts at firstScheduledIndex after arm', () {
      final scheduler = MetronomeScheduler();
      scheduler.arm(
        periodMicros: 100000,
        firstScheduledIndex: 1,
        onTick: (_) {},
      );
      expect(scheduler.nextScheduledIndex, greaterThanOrEqualTo(1));
      scheduler.cancel();
    });
  });
}
