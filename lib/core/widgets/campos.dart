import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/documentos.dart';

/// Campo de texto padrão (usa o `InputDecorationTheme` do app).
///
/// O valor inicial só vale na primeira construção; depois disso o texto é do
/// próprio campo e o provider recebe cada mudança em [aoMudar].
class CampoTexto extends StatelessWidget {
  const CampoTexto({
    super.key,
    required this.rotulo,
    required this.aoMudar,
    this.valor = '',
    this.dica,
    this.teclado,
    this.formatadores,
    this.capitalizacao = TextCapitalization.none,
    this.habilitado = true,
    this.maxLength,
  });

  final String rotulo;
  final String valor;
  final String? dica;
  final ValueChanged<String> aoMudar;
  final TextInputType? teclado;
  final List<TextInputFormatter>? formatadores;
  final TextCapitalization capitalizacao;
  final bool habilitado;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: valor,
      enabled: habilitado,
      keyboardType: teclado,
      inputFormatters: formatadores,
      textCapitalization: capitalizacao,
      maxLength: maxLength,
      onChanged: aoMudar,
      decoration: InputDecoration(
        labelText: rotulo,
        hintText: dica,
        counterText: '',
      ),
    );
  }
}

/// Campo de data que abre o seletor de datas do sistema.
class CampoData extends StatelessWidget {
  const CampoData({
    super.key,
    required this.rotulo,
    required this.valor,
    required this.aoMudar,
    required this.primeira,
    required this.ultima,
    this.inicial,
  });

  final String rotulo;
  final DateTime? valor;
  final ValueChanged<DateTime> aoMudar;
  final DateTime primeira;
  final DateTime ultima;

  /// Data mostrada ao abrir o seletor quando [valor] está vazio.
  final DateTime? inicial;

  DateTime _limitar(DateTime d) {
    if (d.isBefore(primeira)) return primeira;
    if (d.isAfter(ultima)) return ultima;
    return d;
  }

  @override
  Widget build(BuildContext context) {
    final estilo = Theme.of(context).textTheme.bodyLarge;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () async {
        final escolhida = await showDatePicker(
          context: context,
          initialDate: _limitar(valor ?? inicial ?? ultima),
          firstDate: primeira,
          lastDate: ultima,
          // Abre já no campo de digitação (dd/mm/aaaa); o ícone alterna p/ calendário.
          initialEntryMode: DatePickerEntryMode.input,
          fieldHintText: 'dd/mm/aaaa',
          fieldLabelText: rotulo,
        );
        if (escolhida != null) aoMudar(escolhida);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: rotulo,
          suffixIcon: const Icon(Icons.calendar_today_rounded, size: 20),
        ),
        child: Text(
          valor == null ? 'Selecionar' : formatarData(valor!),
          style: estilo,
        ),
      ),
    );
  }
}

/// Campo de senha com botão de mostrar e ocultar.
class CampoSenha extends StatefulWidget {
  const CampoSenha({
    super.key,
    required this.rotulo,
    required this.aoMudar,
    this.dica,
    this.habilitado = true,
  });

  final String rotulo;
  final String? dica;
  final ValueChanged<String> aoMudar;
  final bool habilitado;

  @override
  State<CampoSenha> createState() => _CampoSenhaState();
}

class _CampoSenhaState extends State<CampoSenha> {
  bool _oculta = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      enabled: widget.habilitado,
      obscureText: _oculta,
      enableSuggestions: false,
      autocorrect: false,
      keyboardType: TextInputType.visiblePassword,
      onChanged: widget.aoMudar,
      decoration: InputDecoration(
        labelText: widget.rotulo,
        hintText: widget.dica,
        suffixIcon: IconButton(
          tooltip: _oculta ? 'Mostrar senha' : 'Ocultar senha',
          icon: Icon(
            _oculta ? Icons.visibility_rounded : Icons.visibility_off_rounded,
            size: 20,
          ),
          onPressed: () => setState(() => _oculta = !_oculta),
        ),
      ),
    );
  }
}
