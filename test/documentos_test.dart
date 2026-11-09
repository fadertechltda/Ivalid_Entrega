import 'package:flutter_test/flutter_test.dart';
import 'package:ivalid_entrega/core/utils/documentos.dart';

void main() {
  group('cpfValido', () {
    test('aceita CPF válido, com ou sem máscara', () {
      expect(cpfValido('529.982.247-25'), isTrue);
      expect(cpfValido('52998224725'), isTrue);
    });

    test('recusa dígito verificador errado, sequência repetida e tamanho', () {
      expect(cpfValido('529.982.247-24'), isFalse);
      expect(cpfValido('111.111.111-11'), isFalse);
      expect(cpfValido('5299822472'), isFalse);
      expect(cpfValido(''), isFalse);
    });
  });

  group('cnhValida', () {
    test('aceita número com dígitos verificadores corretos', () {
      expect(cnhValida('22522791508'), isTrue);
    });

    test('recusa dígito errado, sequência repetida e tamanho', () {
      expect(cnhValida('22522791509'), isFalse);
      expect(cnhValida('11111111111'), isFalse);
      expect(cnhValida('2252279150'), isFalse);
    });

    test('calcula os dígitos verificadores', () {
      expect(digitosVerificadoresCnh('225227915'), '08');
    });
  });

  group('placaValida', () {
    test('aceita modelo antigo e Mercosul', () {
      expect(placaValida('ABC-1234'), isTrue);
      expect(placaValida('abc1234'), isTrue);
      expect(placaValida('RFV4B21'), isTrue);
    });

    test('recusa formatos inválidos', () {
      expect(placaValida('AB1234'), isFalse);
      expect(placaValida('ABCD123'), isFalse);
      expect(placaValida(''), isFalse);
    });
  });

  group('datas', () {
    test('anosCompletos considera o dia do aniversário', () {
      final nascimento = DateTime(2000, 5, 10);
      expect(anosCompletos(nascimento, DateTime(2026, 5, 9)), 25);
      expect(anosCompletos(nascimento, DateTime(2026, 5, 10)), 26);
    });

    test('diasAte é negativo quando a data já passou', () {
      final hoje = DateTime(2026, 11, 4, 15, 30);
      expect(diasAte(DateTime(2026, 11, 20), hoje), 16);
      expect(diasAte(DateTime(2026, 11, 4), hoje), 0);
      expect(diasAte(DateTime(2026, 10, 1), hoje), lessThan(0));
    });

    test('formatarData usa dd/MM/aaaa', () {
      expect(formatarData(DateTime(2029, 5, 20)), '20/05/2029');
    });
  });
}
