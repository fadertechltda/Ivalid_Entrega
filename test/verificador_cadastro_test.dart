import 'package:flutter_test/flutter_test.dart';
import 'package:ivalid_entrega/features/cadastro/domain/item_verificacao.dart';
import 'package:ivalid_entrega/features/cadastro/domain/verificador_cadastro.dart';
import 'package:ivalid_entrega/features/entregador/domain/tipo_veiculo.dart';

void main() {
  final hoje = DateTime(2026, 11, 4);

  List<ItemVerificacao> cnhMoto({
    String numero = '22522791508',
    String? categoria = 'A',
    DateTime? primeira,
    DateTime? validade,
    bool ear = true,
    bool curso = true,
  }) => VerificadorCadastro.cnh(
    tipo: TipoVeiculo.moto,
    numero: numero,
    categoria: categoria,
    primeiraHabilitacao: primeira ?? DateTime(2017, 5, 20),
    validade: validade ?? DateTime(2029, 5, 20),
    nascimento: DateTime(1996, 3, 12),
    ear: ear,
    cursoMotofrete: curso,
    hoje: hoje,
  );

  int bloqueios(List<ItemVerificacao> itens) =>
      itens.where((i) => i.estado == EstadoItem.bloqueia).length;

  group('CNH de moto', () {
    test('tudo certo libera o cadastro', () {
      final itens = cnhMoto();
      expect(itens.impedeAvancar, isFalse);
      expect(itens.pendenciasParaRevisao, 0);
    });

    test('categoria B bloqueia', () {
      final itens = cnhMoto(categoria: 'B');
      expect(bloqueios(itens), 1);
      expect(itens.impedeAvancar, isTrue);
    });

    test('número com dígito errado bloqueia', () {
      expect(bloqueios(cnhMoto(numero: '22522791509')), 1);
    });

    test('menos de 2 anos de habilitação bloqueia', () {
      expect(bloqueios(cnhMoto(primeira: DateTime(2025, 6, 1))), 1);
    });

    test('CNH vencida bloqueia', () {
      expect(bloqueios(cnhMoto(validade: DateTime(2026, 10, 1))), 1);
    });

    test('CNH vencendo em menos de 30 dias vai para revisão', () {
      final itens = cnhMoto(validade: DateTime(2026, 11, 20));
      expect(itens.impedeAvancar, isFalse);
      expect(itens.pendenciasParaRevisao, 1);
    });

    test('sem EAR e sem curso não bloqueia, mas vai para revisão', () {
      final itens = cnhMoto(ear: false, curso: false);
      expect(itens.impedeAvancar, isFalse);
      expect(itens.pendenciasParaRevisao, 2);
    });

    test('campo vazio fica aguardando e impede avançar', () {
      final itens = cnhMoto(numero: '');
      expect(itens.impedeAvancar, isTrue);
      expect(bloqueios(itens), 0);
    });
  });

  group('outros veículos', () {
    test('bicicleta não pede CNH', () {
      final itens = VerificadorCadastro.cnh(
        tipo: TipoVeiculo.bicicleta,
        numero: '',
        categoria: null,
        primeiraHabilitacao: null,
        validade: null,
        nascimento: DateTime(1996, 3, 12),
        ear: false,
        cursoMotofrete: false,
        hoje: hoje,
      );
      expect(itens, isEmpty);
    });

    test('carro aceita categoria B', () {
      final itens = VerificadorCadastro.cnh(
        tipo: TipoVeiculo.carro,
        numero: '22522791508',
        categoria: 'B',
        primeiraHabilitacao: DateTime(2024, 1, 10),
        validade: DateTime(2030, 1, 10),
        nascimento: DateTime(2000, 1, 1),
        ear: true,
        cursoMotofrete: false,
        hoje: hoje,
      );
      expect(itens.impedeAvancar, isFalse);
    });
  });

  group('veículo e dados', () {
    test('moto abaixo da cilindrada mínima bloqueia', () {
      final itens = VerificadorCadastro.veiculo(
        tipo: TipoVeiculo.moto,
        placa: 'RFV4B21',
        cilindrada: 110,
        ano: 2021,
        hoje: hoje,
      );
      expect(bloqueios(itens), 1);
    });

    test('moto com mais de 8 anos bloqueia', () {
      final itens = VerificadorCadastro.veiculo(
        tipo: TipoVeiculo.moto,
        placa: 'RFV4B21',
        cilindrada: 150,
        ano: 2015,
        hoje: hoje,
      );
      expect(bloqueios(itens), 1);
    });

    test('dados válidos liberam o passo', () {
      final itens = VerificadorCadastro.dados(
        nome: 'Rafael Souza Lima',
        cpf: '529.982.247-25',
        nascimento: DateTime(1996, 3, 12),
        hoje: hoje,
      );
      expect(itens.impedeAvancar, isFalse);
    });

    test('menor de 18 anos bloqueia', () {
      final itens = VerificadorCadastro.dados(
        nome: 'Rafael Souza Lima',
        cpf: '529.982.247-25',
        nascimento: DateTime(2010, 1, 1),
        hoje: hoje,
      );
      expect(bloqueios(itens), 1);
    });
  });
}
