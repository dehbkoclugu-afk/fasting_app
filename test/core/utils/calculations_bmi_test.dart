import 'package:fasting_app/core/utils/calculations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('BMI is finite even without a height', () {
    expect(Calculations.calculateBMI(70, 0), 0);
    expect(Calculations.calculateBMI(70, -5), 0);
    expect(Calculations.calculateBMI(70, 175), closeTo(22.86, 0.01));
  });
}
