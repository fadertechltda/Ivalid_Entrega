import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

/// Botão principal de largura total (altura 52, raio de controle do tema).
class BotaoPrimario extends StatelessWidget {
  const BotaoPrimario(
    this.texto, {
    super.key,
    this.onPressed,
    this.carregando = false,
    this.cor,
  });

  final String texto;
  final VoidCallback? onPressed;
  final bool carregando;

  /// Cor de fundo; por padrão o vermelho primário do tema.
  final Color? cor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: carregando ? null : onPressed,
        style: cor == null
            ? null
            : ElevatedButton.styleFrom(
                backgroundColor: cor,
                foregroundColor: Colors.white,
              ),
        child: carregando
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Text(
                texto,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}

/// Botão secundário (fundo de chip), mesma forma do primário.
class BotaoSecundario extends StatelessWidget {
  const BotaoSecundario(this.texto, {super.key, this.onPressed});

  final String texto;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: context.chipBg,
          foregroundColor: context.onBg,
        ),
        child: Text(
          texto,
          style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
