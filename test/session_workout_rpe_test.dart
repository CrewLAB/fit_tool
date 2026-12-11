@TestOn('vm')
import 'package:fit_tool/fit_tool.dart';
import 'package:test/test.dart';

SessionMessage? decodeSession(SessionMessage session) {
  final builder = FitFileBuilder(autoDefine: true)
    ..add(
      FileIdMessage()
        ..type = FileType.activity
        ..manufacturer = Manufacturer.garmin.value
        ..timeCreated = DateTime.utc(2026, 12, 2).millisecondsSinceEpoch,
    )
    ..add(session);
  final bytes = builder.build().toBytes();
  return FitFile.fromBytes(bytes).records
      .map((record) => record.message)
      .whereType<SessionMessage>()
      .firstOrNull;
}

void main() {
  group('session workout_rpe (field 193)', () {
    test('reads the rating a watch saved', () {
      final session = decodeSession(
        SessionMessage()
          ..sport = Sport.cycling
          ..totalDistance = 1070
          ..workoutRpe = 30,
      );

      expect(session?.workoutRpe, 30);
      expect(session?.totalDistance, 1070);
    });

    test('returns null when the watch saved no rating', () {
      final session = decodeSession(
        SessionMessage()
          ..sport = Sport.rowing
          ..workoutRpe = 255,
      );

      expect(session?.workoutRpe, isNull);
    });
  });
}
