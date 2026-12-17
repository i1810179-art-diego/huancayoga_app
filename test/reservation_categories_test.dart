import 'package:flutter_test/flutter_test.dart';
import 'package:huancayoga_app/utils/reservation_categories.dart';

void main() {
  test('lee categorías como códigos con etiquetas desde la API', () {
    expect(
      parseReservationCategories({
        'colegio': 'Colegio',
        'adultos_mayores': 'Adultos mayores',
      }),
      {'colegio': 'Colegio', 'adultos_mayores': 'Adultos mayores'},
    );
  });

  test('mantiene compatibilidad con respuestas antiguas en lista', () {
    expect(parseReservationCategories(['Colegio', 'Instituto']), {
      'Colegio': 'Colegio',
      'Instituto': 'Instituto',
    });
  });

  test('rechaza categorías con tipos inesperados', () {
    expect(
      () => parseReservationCategories({'colegio': 1}),
      throwsFormatException,
    );
  });
}
