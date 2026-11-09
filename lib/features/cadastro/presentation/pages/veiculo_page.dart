import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/mascaras.dart';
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
import '../widgets/veiculo_icone.dart';
import 'cnh_page.dart';
import 'fotos_page.dart';

/// Passo 2: tipo de veículo. Moto e carro pedem placa; bicicleta pula a CNH.
class VeiculoPage extends StatelessWidget {
  const VeiculoPage({super.key});

  static const List<int> _cilindradas = [110, 125, 150, 160, 300];

  @override
  Widget build(BuildContext context) {
    return Consumer<CadastroProvider>(
      builder: (context, p, _) {
        final itens = p.itensVeiculo;
        final moto = p.veiculo == TipoVeiculo.moto;
        return TelaPadrao(
          cabecalho: PageHeader(
            leading: TelaPadrao.botaoVoltar(context),
            title: 'Seu veículo',
            subtitle: 'Passo 2 de 6',
          ),
          filhos: [
            const EtapaProgresso(atual: 2),
            Row(
              children: [
                for (final tipo in TipoVeiculo.values) ...[
                  if (tipo != TipoVeiculo.values.first)
                    const SizedBox(width: 8),
                  Expanded(
                    child: _OpcaoVeiculo(
                      tipo: tipo,
                      selecionado: p.veiculo == tipo,
                      aoTocar: () => p.escolherVeiculo(tipo),
                    ),
                  ),
                ],
              ],
            ),
            if (p.veiculo.exigePlaca)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: CampoTexto(
                      rotulo: 'Placa',
                      valor: p.placa,
                      formatadores: const <TextInputFormatter>[MascaraPlaca()],
                      capitalizacao: TextCapitalization.characters,
                      aoMudar: (v) => p.atualizar(() => p.placa = v),
                    ),
                  ),
                  if (moto) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: p.cilindrada,
                        decoration: const InputDecoration(
                          labelText: 'Cilindrada (cc)',
                        ),
                        items: [
                          for (final cc in _cilindradas)
                            DropdownMenuItem(value: cc, child: Text('$cc')),
                        ],
                        onChanged: (v) {
                          if (v != null) p.atualizar(() => p.cilindrada = v);
                        },
                      ),
                    ),
                  ],
                ],
              ),
            if (moto)
              CampoTexto(
                rotulo: 'Ano de fabricação',
                valor: p.anoVeiculo?.toString() ?? '',
                teclado: TextInputType.number,
                maxLength: 4,
                formatadores: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                ],
                aoMudar: (v) => p.atualizar(() => p.anoVeiculo = int.tryParse(v)),
              ),
            ListaVerificacao(itens),
          ],
          rodape: BotaoPrimario(
            'Continuar',
            onPressed: itens.impedeAvancar
                ? null
                : () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => p.veiculo.exigeCnh
                          ? const CnhPage()
                          : const FotosPage(),
                    ),
                  ),
          ),
        );
      },
    );
  }
}

class _OpcaoVeiculo extends StatelessWidget {
  const _OpcaoVeiculo({
    required this.tipo,
    required this.selecionado,
    required this.aoTocar,
  });

  final TipoVeiculo tipo;
  final bool selecionado;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final cor = selecionado ? context.redText : context.onBg;
    return Semantics(
      button: true,
      selected: selecionado,
      label: tipo.rotulo,
      excludeSemantics: true,
      child: Material(
        color: selecionado ? context.softBg(AppColors.redPrimary) : context.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.tile),
          side: BorderSide(
            color: selecionado ? AppColors.redPrimary : context.outline,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: aoTocar,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              children: [
                Icon(tipo.icone, color: cor, size: 28),
                const SizedBox(height: 6),
                Text(
                  tipo.rotulo,
                  style: textoForte(context, tamanho: 12.5).copyWith(color: cor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
