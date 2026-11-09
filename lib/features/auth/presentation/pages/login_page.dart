import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/botoes.dart';
import '../../../../core/widgets/campos.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/tela_padrao.dart';
import '../../../../core/widgets/textos.dart';
import '../providers/auth_provider.dart';
import 'ativar_conta_page.dart';

/// Entrada de quem já tem conta (e-mail e senha).
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String _email = '';
  String _senha = '';

  bool get _preenchido => _email.contains('@') && _senha.isNotEmpty;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthProvider>().limparErro();
    });
  }

  Future<void> _entrar() async {
    final navegador = Navigator.of(context);
    final ok = await context.read<AuthProvider>().entrar(_email, _senha);
    // O portal de sessão (home) troca para o app sozinho; só fecha esta tela.
    if (ok) navegador.popUntil((rota) => rota.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return TelaPadrao(
      cabecalho: PageHeader(
        leading: TelaPadrao.botaoVoltar(context),
        title: 'Entrar',
        subtitle: 'Use o e-mail e a senha da sua conta',
      ),
      filhos: [
        CampoTexto(
          rotulo: 'E-mail',
          teclado: TextInputType.emailAddress,
          habilitado: !auth.carregando,
          aoMudar: (v) => setState(() => _email = v),
        ),
        CampoSenha(
          rotulo: 'Senha',
          habilitado: !auth.carregando,
          aoMudar: (v) => setState(() => _senha = v),
        ),
        if (auth.erro != null)
          Text(
            auth.erro!,
            style: textoSuave(context, tamanho: 13).copyWith(
              color: context.redText,
              fontWeight: FontWeight.w600,
            ),
          ),
        TextButton(
          onPressed: auth.carregando
              ? null
              : () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const AtivarContaPage(),
                  ),
                ),
          child: const Text('Tenho um código de acesso'),
        ),
      ],
      rodape: BotaoPrimario(
        'Entrar',
        carregando: auth.carregando,
        onPressed: _preenchido ? _entrar : null,
      ),
    );
  }
}
