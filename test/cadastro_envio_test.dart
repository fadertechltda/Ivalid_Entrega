import 'package:flutter_test/flutter_test.dart';
import 'package:ivalid_entrega/core/utils/documentos.dart';
import 'package:ivalid_entrega/features/entregador/domain/cadastro_envio.dart';
import 'package:ivalid_entrega/features/entregador/domain/tipo_veiculo.dart';

CadastroEnvio _envio({TipoVeiculo veiculo = TipoVeiculo.moto}) => CadastroEnvio(
  nome: ' Rafael Souza Lima ',
  cpf: '529.982.247-25',
  email: ' Rafael@Exemplo.com ',
  telefone: '(62) 99999-0000',
  nascimento: DateTime(1996, 3, 12),
  veiculo: veiculo,
  placa: veiculo == TipoVeiculo.bicicleta ? null : 'RFV4B21',
  cilindrada: 150,
  anoVeiculo: 2022,
  cnhNumero: veiculo == TipoVeiculo.bicicleta ? null : '123.456.789-01',
  cnhCategoria: 'A',
  cnhPrimeiraHabilitacao: DateTime(2016, 5, 2),
  cnhValidade: DateTime(2030, 5, 20),
  ear: true,
  cursoMotofrete: true,
  aceiteLgpd: true,
  pendenciasParaRevisao: 0,
  semelhanca: 0.9,
);

void main() {
  group('CadastroEnvio.toJson (contrato com a API)', () {
    test('envia só dígitos no CPF e na CNH e e-mail em minúsculas', () {
      final json = _envio().toJson();
      expect(json['cpf'], '52998224725');
      expect(json['cnhNumero'], '12345678901');
      expect(json['email'], 'rafael@exemplo.com');
      expect(json['nomeCompleto'], 'Rafael Souza Lima');
      expect(json['veiculoTipo'], 'MOTO');
      expect(json['nascimento'], '1996-03-12');
      expect(json['aceiteLgpd'], true);
    });

    test('não envia a semelhança facial nem pendências à API', () {
      final json = _envio().toJson();
      expect(json.containsKey('semelhanca'), isFalse);
      expect(json.containsKey('pendenciasParaRevisao'), isFalse);
    });

    test('bicicleta vai sem CNH nem placa', () {
      final json = _envio(veiculo: TipoVeiculo.bicicleta).toJson();
      expect(json['veiculoTipo'], 'BICICLETA');
      expect(json['cnhNumero'], isNull);
      expect(json['veiculoPlaca'], isNull);
    });
  });

  group('StatusCadastroApi', () {
    test('converte o status da API', () {
      expect(StatusCadastroApi.doApi('APROVADO'), StatusCadastro.aprovado);
      expect(StatusCadastroApi.doApi('RECUSADO'), StatusCadastro.reprovado);
      expect(StatusCadastroApi.doApi('EM_ANALISE'), StatusCadastro.emAnalise);
      expect(StatusCadastroApi.doApi(null), StatusCadastro.emAnalise);
    });
  });

  group('emailValido', () {
    test('aceita formato comum', () => expect(emailValido('a@b.com'), isTrue));
    test('recusa sem arroba ou sem domínio', () {
      expect(emailValido('ab.com'), isFalse);
      expect(emailValido('a@b'), isFalse);
      expect(emailValido(''), isFalse);
    });
  });
}
