import 'package:drift/drift.dart';

/// Daily side-effect, appetite, and food-noise check-in log.
class SymptomLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get loggedAt => dateTime()();
  IntColumn get nausea => integer().withDefault(const Constant(0))(); // 0-3
  IntColumn get fatigue => integer().withDefault(const Constant(0))(); // 0-3
  IntColumn get constipation =>
      integer().withDefault(const Constant(0))(); // 0-3
  IntColumn get reflux => integer().withDefault(const Constant(0))(); // 0-3
  IntColumn get headache => integer().withDefault(const Constant(0))(); // 0-3
  IntColumn get foodNoise => integer().withDefault(const Constant(1))(); // 0-5
  IntColumn get appetite => integer().withDefault(const Constant(2))(); // 0-5
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
