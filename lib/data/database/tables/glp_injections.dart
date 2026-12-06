import 'package:drift/drift.dart';

class GlpInjections extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get medicationId => text()(); // semaglutide, tirzepatide, etc.
  TextColumn get brandLabel => text().withDefault(const Constant(''))();
  RealColumn get doseMg => real()();
  TextColumn get site => text()(); // abdomen_left, thigh_right, oral, etc.
  DateTimeColumn get injectedAt => dateTime()();
  IntColumn get painLevel => integer().nullable()(); // 0-3 optional
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
