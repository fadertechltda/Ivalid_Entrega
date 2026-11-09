import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

/// Texto secundário (13, cor suave com contraste mínimo de 4,5:1).
TextStyle textoSuave(BuildContext context, {double tamanho = 13}) =>
    GoogleFonts.inter(fontSize: tamanho, color: context.onBgMuted);

/// Texto de destaque dentro de cards.
TextStyle textoForte(BuildContext context, {double tamanho = 15}) =>
    GoogleFonts.inter(
      fontSize: tamanho,
      fontWeight: FontWeight.w700,
      color: context.onBg,
    );
