import 'package:flutter_test/flutter_test.dart';
import 'package:recetario_app/utils/date_format.dart';

void main() {
  group('Fecha en español', () {
    test('tarde con minutos de un dígito', () {
      expect(formatDateEs(DateTime(2026, 11, 25, 15, 4)), '25 nov 2026, 3:04 p. m.');
    });

    test('medianoche y mediodía se muestran como 12', () {
      expect(formatDateEs(DateTime(2026, 1, 1, 0, 30)), '1 ene 2026, 12:30 a. m.');
      expect(formatDateEs(DateTime(2026, 12, 1, 12, 0)), '1 dic 2026, 12:00 p. m.');
    });

    test('sin fecha', () {
      expect(formatDateEs(null), 'Sin dato');
    });
  });
}
