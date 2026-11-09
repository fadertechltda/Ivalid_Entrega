import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Mapa ilustrativo com a rota da entrega.
///
/// É só um desenho: o mapa de verdade (OpenStreetMap, como no painel) entra
/// junto da navegação até o cliente.
class MapaEstilizado extends StatelessWidget {
  const MapaEstilizado({super.key, this.altura = 140});

  final double altura;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Mapa ilustrativo da rota até o cliente',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.tile),
        child: SizedBox(
          height: altura,
          width: double.infinity,
          child: CustomPaint(
            painter: _MapaPainter(
              fundo: context.chipBg,
              rua: context.outline,
              rota: AppColors.redPrimary,
              origem: AppColors.greenAccent,
            ),
          ),
        ),
      ),
    );
  }
}

class _MapaPainter extends CustomPainter {
  _MapaPainter({
    required this.fundo,
    required this.rua,
    required this.rota,
    required this.origem,
  });

  final Color fundo;
  final Color rua;
  final Color rota;
  final Color origem;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(Offset.zero & size, Paint()..color = fundo);

    final ruas = Paint()
      ..color = rua
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;
    for (final y in [0.23, 0.69]) {
      canvas.drawLine(Offset(0, h * y), Offset(w, h * y), ruas);
    }
    for (final x in [0.22, 0.56, 0.81]) {
      canvas.drawLine(Offset(w * x, 0), Offset(w * x, h), ruas);
    }

    final caminho = Path()
      ..moveTo(w * 0.12, h * 0.77)
      ..lineTo(w * 0.22, h * 0.69)
      ..lineTo(w * 0.22, h * 0.23)
      ..lineTo(w * 0.56, h * 0.23)
      ..lineTo(w * 0.56, h * 0.69)
      ..lineTo(w * 0.81, h * 0.69);
    canvas.drawPath(
      caminho,
      Paint()
        ..color = rota
        ..strokeWidth = 3.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.drawCircle(Offset(w * 0.12, h * 0.77), 7, Paint()..color = origem);
    canvas.drawCircle(Offset(w * 0.81, h * 0.69), 8, Paint()..color = rota);
  }

  @override
  bool shouldRepaint(_MapaPainter antigo) =>
      antigo.fundo != fundo ||
      antigo.rua != rua ||
      antigo.rota != rota ||
      antigo.origem != origem;
}
