/// Modos em que o entregador pode ficar online (a API informa quais valem agora).
class ModoAtuacao {
  ModoAtuacao._();

  static const String mercado = 'MERCADO';
  static const String ivalid = 'IVALID';

  static String rotulo(String modo) =>
      modo == mercado ? 'Meu mercado' : 'Entregas Ivalid';
}

/// Dados do entregador logado (`GET api/app/entregadores/me`).
///
/// A API não devolve CPF, CNH nem documentos: o app só mostra o necessário.
class PerfilEntregador {
  const PerfilEntregador({
    required this.nome,
    required this.email,
    required this.modosAtuacao,
    this.telefone,
    this.supermercadoNome,
    this.emJornadaDoMercado = false,
    this.parceiroAprovado = false,
  });

  factory PerfilEntregador.fromJson(Map<String, dynamic> json) {
    final modos = json['modosAtuacao'];
    return PerfilEntregador(
      nome: (json['nomeCompleto'] as String?) ?? 'Entregador',
      email: (json['email'] as String?) ?? '',
      telefone: json['telefone'] as String?,
      supermercadoNome: json['supermercadoNome'] as String?,
      emJornadaDoMercado: json['emJornadaDoMercado'] == true,
      parceiroAprovado: json['parceiroStatus'] == 'APROVADO',
      modosAtuacao: modos is List
          ? modos.whereType<String>().toList()
          : const <String>[],
    );
  }

  final String nome;
  final String email;
  final String? telefone;

  /// Preenchido para quem trabalha para um mercado.
  final String? supermercadoNome;

  /// Dentro da carga horária do mercado só chegam corridas do mercado.
  final bool emJornadaDoMercado;
  final bool parceiroAprovado;

  /// Modos em que pode ficar online agora.
  final List<String> modosAtuacao;

  String get primeiroNome => nome.trim().split(RegExp(r'\s+')).first;
}
