import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Barra segmentada do cadastro ("Passo 3 de 6").
class EtapaProgresso extends StatelessWidget {
  const EtapaProgresso({super.key, required this.atual, this.total = 6});

  final int atual;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Passo $atual de $total',
      excludeSemantics: true,
      child: Row(
        children: [
          for (var i = 1; i <= total; i++) ...[
            if (i > 1) const SizedBox(width: 4),
            Expanded(
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: i <= atual ? AppColors.redPrimary : context.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
