import 'package:flutter_test/flutter_test.dart';
import 'package:recetario_app/utils/validators.dart';

void main() {
  group('Correo institucional', () {
    test('acepta un correo @tecdesoftware.edu.mx', () {
      expect(Validators.isInstitutionalEmail('alumno@tecdesoftware.edu.mx'), isTrue);
    });

    test('ignora mayúsculas y espacios alrededor', () {
      expect(Validators.isInstitutionalEmail('  Alumno@TecDeSoftware.edu.mx '), isTrue);
    });

    test('rechaza otros dominios', () {
      expect(Validators.isInstitutionalEmail('alumno@gmail.com'), isFalse);
    });

    test('rechaza dominios que solo se parecen', () {
      expect(Validators.isInstitutionalEmail('alumno@tecdesoftware.edu.mx.com'), isFalse);
      expect(Validators.isInstitutionalEmail('alumno@mail.tecdesoftware.edu.mx'), isFalse);
    });
  });

  group('Contraseña segura', () {
    test('acepta una contraseña que cumple todas las reglas', () {
      expect(Validators.isStrongPassword('Hola1234!'), isTrue);
    });

    test('rechaza si falta alguna regla', () {
      expect(Validators.isStrongPassword('Ho1!'), isFalse, reason: 'muy corta');
      expect(Validators.isStrongPassword('hola1234!'), isFalse, reason: 'sin mayúscula');
      expect(Validators.isStrongPassword('HOLA1234!'), isFalse, reason: 'sin minúscula');
      expect(Validators.isStrongPassword('Holaaaaa!'), isFalse, reason: 'sin número');
      expect(Validators.isStrongPassword('Hola12345'), isFalse, reason: 'sin símbolo');
    });
  });
}
