import 'package:flutter/services.dart';

/// Máscara de CPF enquanto o usuário digita: `000.000.000-00`.
class MascaraCpf extends TextInputFormatter {
  const MascaraCpf();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue anterior,
    TextEditingValue novo,
  ) {
    final digitos = novo.text.replaceAll(RegExp(r'\D'), '');
    final limitado = digitos.length > 11 ? digitos.substring(0, 11) : digitos;
    final buffer = StringBuffer();
    for (var i = 0; i < limitado.length; i++) {
      if (i == 3 || i == 6) buffer.write('.');
      if (i == 9) buffer.write('-');
      buffer.write(limitado[i]);
    }
    final texto = buffer.toString();
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}

/// Placa em maiúsculas, só letras, números e hífen, no máximo 8 caracteres.
class MascaraPlaca extends TextInputFormatter {
  const MascaraPlaca();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue anterior,
    TextEditingValue novo,
  ) {
    var texto = novo.text.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9-]'), '');
    if (texto.length > 8) texto = texto.substring(0, 8);
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}
