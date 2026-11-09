import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/botoes.dart';
import '../../../../core/widgets/ivalid_card.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/tela_padrao.dart';
import '../../../../core/widgets/textos.dart';
import '../../../auth/presentation/pages/ativar_conta_page.dart';
import '../../../entregador/data/entregador_repository.dart';
import '../../../entregador/data/entregador_repository_exemplo.dart';
import '../../../entregador/domain/cadastro_envio.dart';
import '../../../operacao/presentation/pages/main_page.dart';
import '../providers/cadastro_pendente_provider.dart';
import '../widgets/etapa_progresso.dart';

/// Passo 6: acompanha a análise feita pela equipe Ivalid.
///
/// Consulta a situação pelo protocolo (a cada 20 s e no botão "Atualizar").
/// O app lembra o protocolo: se for fechado, volta direto para esta tela.
/// Aprovado, o entregador recebe o código por e-mail e ativa a conta.
class AnalisePage extends StatefulWidget {
  const AnalisePage({super.key, required this.protocolo});

  final String protocolo;

  @override
  State<AnalisePage> createState() => _AnalisePageState();
}

class _AnalisePageState extends State<AnalisePage> {
  static const Duration _intervalo = Duration(seconds: 20);

  StatusCadastro _status = StatusCadastro.emAnalise;
  bool _consultando = false;
  String? _erro;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _consultar();
    });
    _timer = Timer.periodic(_intervalo, (_) => _consultar());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _consultar() async {
    if (_consultando) return;
    setState(() => _consultando = true);
    try {
      final status = await context
          .read<EntregadorRepository>()
          .buscarSituacaoCadastro(widget.protocolo);
      if (!mounted) return;
      setState(() {
        _status = status;
        _erro = null;
      });
      if (status != StatusCadastro.emAnalise) _timer?.cancel();
    } on EntregadorException catch (e) {
      if (mounted) setState(() => _erro = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _erro = 'Não foi possível atualizar agora.');
      }
    }
    if (mounted) setState(() => _consultando = false);
  }

  /// Esquece o pedido recusado; o portão de sessão volta às boas-vindas.
  Future<void> _recomecar() async {
    final navegador = Navigator.of(context);
    await context.read<CadastroPendenteProvider>().limpar();
    navegador.popUntil((rota) => rota.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final recusado = _status == StatusCadastro.reprovado;
    final aprovado = _status == StatusCadastro.aprovado;
    final emExemplo =
        kDebugMode &&
        context.read<EntregadorRepository>() is EntregadorRepositoryExemplo;

    return TelaPadrao(
      cabecalho: PageHeader(
        leading: PageHeader.iconSlot(
          backgroundColor: aprovado
              ? AppColors.greenAccent
              : AppColors.redPrimary,
          child: Icon(
            aprovado ? Icons.check_rounded : Icons.schedule_rounded,
            color: Colors.white,
          ),
        ),
        title: aprovado
            ? 'Cadastro aprovado'
            : recusado
            ? 'Cadastro não aprovado'
            : 'Em análise',
        subtitle: 'Passo 6 de 6',
      ),
      filhos: [
        const EtapaProgresso(atual: 6),
        IvalidCard(
          child: Column(
            children: [
              const _Etapa('Dados e CPF', 'Recebidos', _Situacao.feita),
              const _Etapa('CNH e veículo', 'Regras aplicadas', _Situacao.feita),
              _Etapa(
                'Revisão da equipe Ivalid',
                aprovado
                    ? 'Aprovado'
                    : recusado
                    ? 'Não aprovado'
                    : 'Prazo estimado: até 1 dia útil',
                aprovado || recusado ? _Situacao.feita : _Situacao.aguardando,
                ultima: true,
              ),
            ],
          ),
        ),
        IvalidCard(
          borderColor: context.outline,
          child: Text(
            aprovado
                ? 'Enviamos um código de acesso para o e-mail do cadastro. '
                      'Use-o para criar sua senha e entrar.'
                : recusado
                ? 'Seu cadastro não foi aprovado desta vez. Confira os dados '
                      'e envie um novo pedido.'
                : 'Esta tela atualiza sozinha. Você pode fechar o app: ao '
                      'abrir de novo, voltamos para cá.',
            style: textoSuave(context),
          ),
        ),
        if (_erro != null)
          Text(_erro!, style: textoSuave(context, tamanho: 12)),
      ],
      rodape: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (aprovado)
            BotaoPrimario(
              'Ativar minha conta',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const AtivarContaPage()),
              ),
            )
          else if (recusado)
            BotaoPrimario('Fazer novo cadastro', onPressed: _recomecar)
          else
            BotaoSecundario(
              _consultando ? 'Atualizando…' : 'Atualizar',
              onPressed: _consultando ? null : _consultar,
            ),
          // Atalho só da demonstração; a versão real depende da aprovação da equipe.
          if (emExemplo)
            TextButton(
              onPressed: () => Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute<void>(builder: (_) => const MainPage()),
                (rota) => false,
              ),
              child: const Text('Simular aprovação e entrar'),
            ),
        ],
      ),
    );
  }
}

enum _Situacao { feita, aguardando }

class _Etapa extends StatelessWidget {
  const _Etapa(this.titulo, this.detalhe, this.situacao, {this.ultima = false});

  final String titulo;
  final String detalhe;
  final _Situacao situacao;
  final bool ultima;

  @override
  Widget build(BuildContext context) {
    final feita = situacao == _Situacao.feita;
    return Padding(
      padding: EdgeInsets.only(bottom: ultima ? 0 : 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: feita ? AppColors.greenAccent : AppColors.yellowAccent,
            ),
            child: Icon(
              feita ? Icons.check_rounded : Icons.schedule_rounded,
              size: 15,
              color: feita ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: textoForte(context, tamanho: 14)),
                Text(detalhe, style: textoSuave(context, tamanho: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
