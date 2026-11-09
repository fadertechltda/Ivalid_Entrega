/// Validações de documentos brasileiros usadas no cadastro do entregador.
///
/// Funções puras (sem acesso a rede ou relógio), para serem testadas à parte.
/// A API repete as mesmas regras: o app só antecipa o erro ao usuário.
library;

/// Mantém só os dígitos de [valor].
String somenteDigitos(String? valor) =>
    (valor ?? '').replaceAll(RegExp(r'\D'), '');

/// E-mail em formato comum (a API valida de novo e o código confirma que é seu).
bool emailValido(String? valor) => RegExp(
  r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
).hasMatch((valor ?? '').trim());

bool _todosIguais(String digitos) => RegExp(r'^(\d)\1+$').hasMatch(digitos);

/// CPF com 11 dígitos e dígitos verificadores corretos (módulo 11).
bool cpfValido(String? valor) {
  final d = somenteDigitos(valor);
  if (d.length != 11 || _todosIguais(d)) return false;
  for (var tamanho = 9; tamanho < 11; tamanho++) {
    var soma = 0;
    for (var i = 0; i < tamanho; i++) {
      soma += int.parse(d[i]) * (tamanho + 1 - i);
    }
    final digito = ((soma * 10) % 11) % 10;
    if (digito != int.parse(d[tamanho])) return false;
  }
  return true;
}

/// Calcula os dois dígitos verificadores da CNH a partir dos 9 primeiros.
String digitosVerificadoresCnh(String base9) {
  var soma = 0;
  var peso = 9;
  for (var i = 0; i < 9; i++) {
    soma += int.parse(base9[i]) * peso;
    peso--;
  }
  var d1 = soma % 11;
  var desconto = 0;
  if (d1 >= 10) {
    d1 = 0;
    desconto = 2;
  }

  soma = 0;
  peso = 1;
  for (var i = 0; i < 9; i++) {
    soma += int.parse(base9[i]) * peso;
    peso++;
  }
  var d2 = (soma % 11) - desconto;
  if (d2 < 0) d2 += 11;
  if (d2 >= 10) d2 = 0;

  return '$d1$d2';
}

/// Número da CNH com 11 dígitos e dígitos verificadores corretos.
bool cnhValida(String? valor) {
  final d = somenteDigitos(valor);
  if (d.length != 11 || _todosIguais(d)) return false;
  return digitosVerificadoresCnh(d.substring(0, 9)) == d.substring(9);
}

/// Placa no modelo antigo (ABC-1234) ou Mercosul (ABC1D23).
bool placaValida(String? valor) {
  final p = (valor ?? '').toUpperCase().replaceAll('-', '');
  return RegExp(r'^[A-Z]{3}\d{4}$').hasMatch(p) ||
      RegExp(r'^[A-Z]{3}\d[A-Z]\d{2}$').hasMatch(p);
}

DateTime _soData(DateTime d) => DateTime(d.year, d.month, d.day);

/// Anos completos entre [desde] e [hoje] (idade, tempo de habilitação).
int anosCompletos(DateTime desde, DateTime hoje) {
  var anos = hoje.year - desde.year;
  final aindaNaoFez =
      hoje.month < desde.month ||
      (hoje.month == desde.month && hoje.day < desde.day);
  if (aindaNaoFez) anos--;
  return anos;
}

/// Dias de [hoje] até [data] (negativo quando já passou).
int diasAte(DateTime data, DateTime hoje) =>
    _soData(data).difference(_soData(hoje)).inDays;

/// `dd/MM/aaaa`.
String formatarData(DateTime data) {
  String dois(int n) => n.toString().padLeft(2, '0');
  return '${dois(data.day)}/${dois(data.month)}/${data.year}';
}
