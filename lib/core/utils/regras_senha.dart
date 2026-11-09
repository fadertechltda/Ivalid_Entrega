/// Regras de senha para CRIAR a senha (ativação da conta). Iguais às da API e
/// do Ivalid_Flutter. O login não usa estas regras.
class RegrasSenha {
  RegrasSenha._();

  static const int tamanhoMinimo = 7;

  static const String dica =
      'Mínimo $tamanhoMinimo caracteres, com letra maiúscula, minúscula e número.';

  static final RegExp _maiuscula = RegExp(r'\p{Lu}', unicode: true);
  static final RegExp _minuscula = RegExp(r'\p{Ll}', unicode: true);
  static final RegExp _numero = RegExp(r'[0-9]');

  /// Mensagem de erro para o campo, ou null quando a senha é válida.
  static String? validar(String valor) {
    if (valor.length < tamanhoMinimo) return 'Mínimo $tamanhoMinimo caracteres';
    if (!_maiuscula.hasMatch(valor)) return 'Inclua uma letra maiúscula';
    if (!_minuscula.hasMatch(valor)) return 'Inclua uma letra minúscula';
    if (!_numero.hasMatch(valor)) return 'Inclua um número';
    return null;
  }
}
