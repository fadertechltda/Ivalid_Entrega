import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/regras_senha.dart';
import '../../../../core/widgets/botoes.dart';
import '../../../../core/widgets/campos.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/tela_padrao.dart';
import '../../../../core/widgets/textos.dart';
import '../providers/auth_provider.dart';

/// Primeiro acesso: e-mail, código recebido (do mercado ou da Equipe Ivalid)
/// e a senha que o entregador escolhe.
class AtivarContaPage extends StatefulWidget {
  const AtivarContaPage({super.key});

  @override
  State<AtivarContaPage> createState() => _AtivarContaPageState();
}

class _AtivarContaPageState extends State<AtivarContaPage> {
  String _email = '';
  String _codigo = '';
  String _senha = '';
  String _confirmacao = '';

  /// O código tem 8 letras e números; o hífen é opcional.
  bool get _codigoCompleto =>
      _codigo.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').length == 8;

  String? get _erroSenha => _senha.isEmpty ? null : RegrasSenha.validar(_senha);

  bool get _confirmacaoDiferente =>
      _confirmacao.isNotEmpty && _confirmacao != _senha;

  bool get _pronto =>
      _email.contains('@') &&
      _codigoCompleto &&
      RegrasSenha.validar(_senha) == null &&
      _confirmacao == _senha;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthProvider>().limparErro();
    });
  }

  Future<void> _ativar() async {
    final navegador = Navigator.of(context);
    final ok = await context.read<AuthProvider>().ativarConta(
      email: _email,
      codigo: _codigo,
      senha: _senha,
    );
    if (ok) navegador.popUntil((rota) => rota.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final estiloErro = textoSuave(
      context,
      tamanho: 13,
    ).copyWith(color: context.redText, fontWeight: FontWeight.w600);

    return TelaPadrao(
      cabecalho: PageHeader(
        leading: TelaPadrao.botaoVoltar(context),
        title: 'Ativar conta',
        subtitle: 'Use o código que você recebeu',
      ),
      filhos: [
        CampoTexto(
          rotulo: 'E-mail',
          dica: 'O mesmo e-mail do cadastro',
          teclado: TextInputType.emailAddress,
          habilitado: !auth.carregando,
          aoMudar: (v) => setState(() => _email = v),
        ),
        CampoTexto(
          rotulo: 'Código de acesso',
          dica: 'Ex.: K7M4-9QXA',
          capitalizacao: TextCapitalization.characters,
          maxLength: 9,
          habilitado: !auth.carregando,
          aoMudar: (v) => setState(() => _codigo = v),
        ),
        CampoSenha(
          rotulo: 'Crie uma senha',
          dica: RegrasSenha.dica,
          habilitado: !auth.carregando,
          aoMudar: (v) => setState(() => _senha = v),
        ),
        if (_erroSenha != null) Text(_erroSenha!, style: estiloErro),
        CampoSenha(
          rotulo: 'Repita a senha',
          habilitado: !auth.carregando,
          aoMudar: (v) => setState(() => _confirmacao = v),
        ),
        if (_confirmacaoDiferente)
          Text('As senhas não são iguais', style: estiloErro),
        if (auth.erro != null) Text(auth.erro!, style: estiloErro),
      ],
      rodape: BotaoPrimario(
        'Ativar e entrar',
        carregando: auth.carregando,
        onPressed: _pronto ? _ativar : null,
      ),
    );
  }
}
