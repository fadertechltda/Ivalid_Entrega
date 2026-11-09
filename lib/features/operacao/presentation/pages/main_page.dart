import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/operacao_provider.dart';
import 'ganhos_page.dart';
import 'home_page.dart';
import 'perfil_page.dart';

/// Casca do entregador aprovado: Início, Ganhos e Perfil.
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _indice = 0;

  @override
  void initState() {
    super.initState();
    // Depois do primeiro quadro, para não notificar durante a construção.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<OperacaoProvider>().carregarPerfil();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _indice,
        children: const [HomePage(), GanhosPage(), PerfilPage()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        backgroundColor: context.surface,
        indicatorColor: context.softBg(AppColors.redPrimary),
        onDestinationSelected: (i) => setState(() => _indice = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_rounded),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_rounded),
            label: 'Ganhos',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_rounded),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
