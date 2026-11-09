import '../../../core/utils/documentos.dart';
import 'tipo_veiculo.dart';

/// Situação do cadastro do entregador na análise da equipe Ivalid.
enum StatusCadastro { emAnalise, aprovado, reprovado }

extension StatusCadastroApi on StatusCadastro {
  /// Converte o `parceiroStatus` da API. Valor desconhecido segue "em análise".
  static StatusCadastro doApi(String? valor) => switch (valor) {
    'APROVADO' => StatusCadastro.aprovado,
    'RECUSADO' => StatusCadastro.reprovado,
    _ => StatusCadastro.emAnalise,
  };
}

/// Dados enviados à API ao fim do cadastro (`POST api/app/entregadores/cadastro`).
///
/// A API repete todas as validações. Documentos e selfie ainda não são
/// enviados: entram na etapa de armazenamento de imagens.
class CadastroEnvio {
  const CadastroEnvio({
    required this.nome,
    required this.cpf,
    required this.email,
    required this.telefone,
    required this.nascimento,
    required this.veiculo,
    required this.placa,
    required this.cilindrada,
    required this.anoVeiculo,
    required this.cnhNumero,
    required this.cnhCategoria,
    required this.cnhPrimeiraHabilitacao,
    required this.cnhValidade,
    required this.ear,
    required this.cursoMotofrete,
    required this.aceiteLgpd,
    required this.pendenciasParaRevisao,
    required this.semelhanca,
  });

  final String nome;
  final String cpf;
  final String email;
  final String telefone;
  final DateTime nascimento;
  final TipoVeiculo veiculo;
  final String? placa;
  final int? cilindrada;
  final int? anoVeiculo;
  final String? cnhNumero;
  final String? cnhCategoria;
  final DateTime? cnhPrimeiraHabilitacao;
  final DateTime? cnhValidade;
  final bool ear;
  final bool cursoMotofrete;

  /// Consentimento para tratar os dados na análise (LGPD).
  final bool aceiteLgpd;

  /// Quantos itens não bloqueantes (EAR, curso) seguem para a revisão humana.
  final int pendenciasParaRevisao;

  /// Semelhança entre a selfie e a foto da CNH (0 a 1). Só organiza a fila.
  final double? semelhanca;

  static String _data(DateTime d) => d.toIso8601String().substring(0, 10);

  Map<String, dynamic> toJson() => {
    'nomeCompleto': nome.trim(),
    'cpf': somenteDigitos(cpf),
    'email': email.trim().toLowerCase(),
    'telefone': telefone.trim(),
    'nascimento': _data(nascimento),
    'cnhNumero': cnhNumero == null ? null : somenteDigitos(cnhNumero),
    'cnhCategoria': cnhCategoria,
    'cnhPrimeiraHabilitacao': cnhPrimeiraHabilitacao == null
        ? null
        : _data(cnhPrimeiraHabilitacao!),
    'cnhValidade': cnhValidade == null ? null : _data(cnhValidade!),
    'ear': ear,
    'cursoMotofrete': cursoMotofrete,
    'veiculoTipo': veiculo.name.toUpperCase(),
    'veiculoPlaca': placa,
    'veiculoCilindrada': cilindrada,
    'veiculoAno': anoVeiculo,
    'aceiteLgpd': aceiteLgpd,
  };
}
