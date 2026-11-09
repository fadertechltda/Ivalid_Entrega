import 'package:flutter_test/flutter_test.dart';
import 'package:ivalid_entrega/core/utils/regras_senha.dart';

void main() {
  group('RegrasSenha.validar', () {
    test('aceita senha com maiúscula, minúscula e número', () {
      expect(RegrasSenha.validar('Entrega7'), isNull);
    });

    test('recusa senha curta', () {
      expect(RegrasSenha.validar('Ab1'), 'Mínimo 7 caracteres');
    });

    test('pede o que falta, uma coisa por vez', () {
      expect(RegrasSenha.validar('entrega7'), 'Inclua uma letra maiúscula');
      expect(RegrasSenha.validar('ENTREGA7'), 'Inclua uma letra minúscula');
      expect(RegrasSenha.validar('Entregas'), 'Inclua um número');
    });

    test('reconhece letras com acento', () {
      expect(RegrasSenha.validar('Ótima123'), isNull);
    });
  });
}
