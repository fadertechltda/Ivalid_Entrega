import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/botoes.dart';
import '../../../../core/widgets/ivalid_card.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/tela_padrao.dart';
import '../../../../core/widgets/textos.dart';
import '../../../auth/presentation/pages/login_page.dart';
import '../../../entregador/data/entregador_repository.dart';
import '../../../entregador/data/entregador_repository_exemplo.dart';
import '../../../operacao/presentation/pages/main_page.dart';
import 'dados_page.dart';

/// Primeira tela: entrada do entregador parceiro.
///
/// Entregador de mercado não se cadastra aqui: o próprio mercado o cria no
/// painel e ele entra com o convite recebido.
class BoasVindasPage extends StatelessWidget {
  const BoasVindasPage({super.key});

  @override
  Widget build(BuildContext context) {
    return TelaPadrao(
      cabecalho: PageHeader(
        leading: PageHeader.iconSlot(
          backgroundColor: AppColors.redPrimary,
          child: const Icon(Icons.shopping_bag_rounded, color: Colors.white),
        ),
        title: 'Ivalid Entrega',
        subtitle: 'Entregue e ajude a evitar desperdício',
      ),
      filhos: [
        IvalidCard(
          borderColor: context.outline,
          child: Text(
            'Receba corridas de supermercados perto de você. O cadastro leva '
            'cerca de 5 minutos e precisa de CNH, foto do rosto e do veículo.',
            style: textoSuave(context),
          ),
        ),
        IvalidCard(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const DadosPage()),
          ),
          child: Row(
            children: [
              PageHeader.iconSlot(
                backgroundColor: AppColors.redPrimary,
                child: const Icon(
                  Icons.two_wheeler_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quero ser entregador parceiro',
                      style: textoForte(context),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'A equipe Ivalid analisa seus documentos',
                      style: textoSuave(context),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: context.onBgMuted),
            ],
          ),
        ),
      ],
      rodape: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BotaoSecundario(
            'Já tenho conta · Entrar',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const LoginPage()),
            ),
          ),
          // Só em desenvolvimento com --dart-define=MODO_DEMO=true: abre o app
          // com dados de exemplo, sem login.
          if (kDebugMode &&
              context.read<EntregadorRepository>()
                  is EntregadorRepositoryExemplo)
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const MainPage()),
              ),
              child: const Text('Entrar como demonstração'),
            ),
        ],
      ),
    );
  }
}
