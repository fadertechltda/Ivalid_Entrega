import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/mascaras.dart';
import '../../../../core/widgets/botoes.dart';
import '../../../../core/widgets/campos.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/tela_padrao.dart';
import '../../domain/item_verificacao.dart';
import '../providers/cadastro_provider.dart';
import '../widgets/etapa_progresso.dart';
import '../widgets/lista_verificacao.dart';
import 'veiculo_page.dart';

/// Passo 1: nome, CPF e nascimento, validados enquanto o entregador digita.
class DadosPage extends StatelessWidget {
  const DadosPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CadastroProvider>(
      builder: (context, p, _) {
        final itens = p.itensDados;
        final hoje = p.hoje;
        return TelaPadrao(
          cabecalho: PageHeader(
            leading: TelaPadrao.botaoVoltar(context),
            title: 'Seus dados',
            subtitle: 'Passo 1 de 6',
          ),
          filhos: [
            const EtapaProgresso(atual: 1),
            CampoTexto(
              rotulo: 'Nome completo (como na CNH)',
              valor: p.nome,
              capitalizacao: TextCapitalization.words,
              aoMudar: (v) => p.atualizar(() => p.nome = v),
            ),
            CampoTexto(
              rotulo: 'CPF',
              valor: p.cpf,
              teclado: TextInputType.number,
              formatadores: const <TextInputFormatter>[MascaraCpf()],
              aoMudar: (v) => p.atualizar(() => p.cpf = v),
            ),
            CampoTexto(
              rotulo: 'E-mail',
              dica: 'O código de acesso chega por aqui',
              valor: p.email,
              teclado: TextInputType.emailAddress,
              aoMudar: (v) => p.atualizar(() => p.email = v),
            ),
            CampoTexto(
              rotulo: 'Telefone com DDD',
              valor: p.telefone,
              teclado: TextInputType.phone,
              maxLength: 15,
              formatadores: <TextInputFormatter>[
                FilteringTextInputFormatter.allow(RegExp(r'[0-9()\-\s+]')),
              ],
              aoMudar: (v) => p.atualizar(() => p.telefone = v),
            ),
            CampoData(
              rotulo: 'Data de nascimento',
              valor: p.nascimento,
              primeira: DateTime(1940),
              ultima: hoje,
              inicial: DateTime(hoje.year - 30, 1, 1),
              aoMudar: (v) => p.atualizar(() => p.nascimento = v),
            ),
            ListaVerificacao(itens),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: p.aceiteLgpd,
              onChanged: (v) => p.atualizar(() => p.aceiteLgpd = v ?? false),
              title: const Text(
                'Concordo que a Ivalid use meus dados só para analisar meu '
                'cadastro de entregador (LGPD).',
                style: TextStyle(fontSize: 13),
              ),
            ),
          ],
          rodape: BotaoPrimario(
            'Continuar',
            onPressed: itens.impedeAvancar || !p.aceiteLgpd
                ? null
                : () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(builder: (_) => const VeiculoPage()),
                  ),
          ),
        );
      },
    );
  }
}
