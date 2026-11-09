import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/botoes.dart';
import '../../../../core/widgets/campos.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/tela_padrao.dart';
import '../../../../core/widgets/textos.dart';
import '../../../entregador/domain/tipo_veiculo.dart';
import '../../domain/item_verificacao.dart';
import '../providers/cadastro_provider.dart';
import '../widgets/etapa_progresso.dart';
import '../widgets/lista_verificacao.dart';
import 'fotos_page.dart';

/// Passo 3: dados da CNH com as regras de negócio aplicadas na hora.
class CnhPage extends StatelessWidget {
  const CnhPage({super.key});

  static const List<String> _categorias = ['A', 'AB', 'B', 'C', 'D', 'E'];

  @override
  Widget build(BuildContext context) {
    return Consumer<CadastroProvider>(
      builder: (context, p, _) {
        final itens = p.itensCnh;
        final revisao = itens.pendenciasParaRevisao;
        final hoje = p.hoje;
        return TelaPadrao(
          cabecalho: PageHeader(
            leading: TelaPadrao.botaoVoltar(context),
            title: 'Sua CNH',
            subtitle: 'Passo 3 de 6',
          ),
          filhos: [
            const EtapaProgresso(atual: 3),
            CampoTexto(
              rotulo: 'Número da CNH',
              valor: p.cnhNumero,
              teclado: TextInputType.number,
              maxLength: 11,
              formatadores: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
              ],
              aoMudar: (v) => p.atualizar(() => p.cnhNumero = v),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: p.categoria,
                    decoration: const InputDecoration(labelText: 'Categoria'),
                    items: [
                      for (final c in _categorias)
                        DropdownMenuItem(value: c, child: Text(c)),
                    ],
                    onChanged: (v) {
                      if (v != null) p.atualizar(() => p.categoria = v);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CampoData(
                    rotulo: 'Validade',
                    valor: p.validadeCnh,
                    primeira: DateTime(2000),
                    ultima: DateTime(hoje.year + 15, 12, 31),
                    inicial: hoje,
                    aoMudar: (v) => p.atualizar(() => p.validadeCnh = v),
                  ),
                ),
              ],
            ),
            CampoData(
              rotulo: 'Data da 1ª habilitação',
              valor: p.primeiraHabilitacao,
              primeira: DateTime(1960),
              ultima: hoje,
              inicial: DateTime(hoje.year - 5, 1, 1),
              aoMudar: (v) => p.atualizar(() => p.primeiraHabilitacao = v),
            ),
            Column(
              children: [
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: AppColors.redPrimary,
                  title: Text(
                    'Minha CNH tem a observação EAR',
                    style: textoSuave(context),
                  ),
                  value: p.ear,
                  onChanged: (v) => p.atualizar(() => p.ear = v ?? false),
                ),
                if (p.veiculo == TipoVeiculo.moto)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: AppColors.redPrimary,
                    title: Text(
                      'Fiz o curso especializado de motofrete',
                      style: textoSuave(context),
                    ),
                    value: p.cursoMotofrete,
                    onChanged: (v) =>
                        p.atualizar(() => p.cursoMotofrete = v ?? false),
                  ),
              ],
            ),
            ListaVerificacao(itens),
            if (revisao > 0)
              Text(
                '$revisao item(ns) seguem para revisão, com comprovante.',
                style: textoSuave(context, tamanho: 12),
              ),
          ],
          rodape: BotaoPrimario(
            'Continuar',
            onPressed: itens.impedeAvancar
                ? null
                : () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(builder: (_) => const FotosPage()),
                  ),
          ),
        );
      },
    );
  }
}
