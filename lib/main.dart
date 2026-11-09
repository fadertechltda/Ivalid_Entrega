import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/api/supabase_config.dart';
import 'core/auth/sessao.dart';
import 'core/storage/cadastro_pendente_store.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/autenticacao_service.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/cadastro/presentation/pages/analise_page.dart';
import 'features/cadastro/presentation/pages/boas_vindas_page.dart';
import 'features/cadastro/presentation/providers/cadastro_pendente_provider.dart';
import 'features/cadastro/presentation/providers/cadastro_provider.dart';
import 'features/entregador/data/entregador_repository.dart';
import 'features/entregador/data/entregador_repository_api.dart';
import 'features/entregador/data/entregador_repository_exemplo.dart';
import 'features/entregador/data/prova_de_vida_service_exemplo.dart';
import 'features/entregador/domain/prova_de_vida.dart';
import 'features/operacao/presentation/pages/main_page.dart';
import 'features/operacao/presentation/providers/operacao_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR', null);
  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );
  runApp(const IvalidEntregaApp());
}

class IvalidEntregaApp extends StatefulWidget {
  const IvalidEntregaApp({super.key});

  @override
  State<IvalidEntregaApp> createState() => _IvalidEntregaAppState();
}

class _IvalidEntregaAppState extends State<IvalidEntregaApp> {
  // Criados uma vez só: a API real fala com a WEB_API pelo token do Supabase.
  // Só em debug, `--dart-define=MODO_DEMO=true` troca por dados de exemplo.
  // A prova de vida segue de exemplo até a câmera e o ML Kit entrarem.
  late final EntregadorRepository _repositorio =
      kDebugMode && const bool.fromEnvironment('MODO_DEMO')
      ? EntregadorRepositoryExemplo()
      : EntregadorRepositoryApi();
  late final ProvaDeVidaService _provaDeVida = ProvaDeVidaServiceExemplo();
  late final CadastroPendenteProvider _pendente = CadastroPendenteProvider(
    CadastroPendenteStore(),
  )..carregar();

  @override
  void dispose() {
    _pendente.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<EntregadorRepository>.value(value: _repositorio),
        ChangeNotifierProvider<CadastroPendenteProvider>.value(
          value: _pendente,
        ),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(servico: AutenticacaoService()),
        ),
        ChangeNotifierProvider(
          create: (_) => CadastroProvider(
            repositorio: _repositorio,
            provaDeVida: _provaDeVida,
            pendente: _pendente,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => OperacaoProvider(
            repositorio: _repositorio,
            provaDeVida: _provaDeVida,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Ivalid Entrega',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const PortaoDeSessao(),
      ),
    );
  }
}

/// Tela inicial do app. Com sessão salva abre o app do entregador; sem sessão
/// mas com cadastro enviado, a tela "aguardando aprovação"; senão, as
/// boas-vindas. Acompanha login e logout sozinho.
class PortaoDeSessao extends StatelessWidget {
  const PortaoDeSessao({super.key});

  @override
  Widget build(BuildContext context) {
    final pendente = context.watch<CadastroPendenteProvider>();

    return StreamBuilder<AuthState>(
      stream: Sessao.mudancas,
      builder: (context, _) {
        if (Sessao.logado) {
          // Conta ativada: o pedido de cadastro não precisa mais ser lembrado.
          if (pendente.protocolo != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) {
                context.read<CadastroPendenteProvider>().limpar();
              }
            });
          }
          return const MainPage();
        }
        if (!pendente.carregado) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final protocolo = pendente.protocolo;
        return protocolo == null
            ? const BoasVindasPage()
            : AnalisePage(key: ValueKey(protocolo), protocolo: protocolo);
      },
    );
  }
}
