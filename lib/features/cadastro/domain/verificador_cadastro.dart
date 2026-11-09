import '../../../core/utils/documentos.dart';
import '../../entregador/domain/tipo_veiculo.dart';
import 'item_verificacao.dart';
import 'regras_entrega.dart';

/// Regras de negócio do cadastro (CPF, veículo, CNH).
///
/// Funções puras: recebem os dados e a data de hoje, e devolvem a lista de
/// itens que a tela mostra. A API aplica as mesmas regras de novo.
class VerificadorCadastro {
  VerificadorCadastro._();

  /// `null` = campo vazio (aguardando). `bloqueante: false` = vai para revisão.
  static EstadoItem _estado(bool? condicao, {bool bloqueante = true}) {
    if (condicao == null) return EstadoItem.aguardando;
    if (condicao) return EstadoItem.ok;
    return bloqueante ? EstadoItem.bloqueia : EstadoItem.revisao;
  }

  static List<ItemVerificacao> dados({
    required String nome,
    required String cpf,
    required DateTime? nascimento,
    required DateTime hoje,
    String? email,
    String? telefone,
  }) {
    final palavras = nome.trim().isEmpty
        ? 0
        : nome.trim().split(RegExp(r'\s+')).length;
    return [
      ItemVerificacao(
        'CPF com dígitos verificadores válidos',
        _estado(somenteDigitos(cpf).isEmpty ? null : cpfValido(cpf)),
      ),
      ItemVerificacao(
        'Nome e sobrenome informados',
        _estado(nome.trim().isEmpty ? null : palavras >= 2),
      ),
      ItemVerificacao(
        'Maior de 18 anos',
        _estado(
          nascimento == null ? null : anosCompletos(nascimento, hoje) >= 18,
        ),
      ),
      if (email != null)
        ItemVerificacao(
          'E-mail válido (é por ele que você recebe o código de acesso)',
          _estado(email.trim().isEmpty ? null : emailValido(email)),
        ),
      if (telefone != null)
        ItemVerificacao(
          'Telefone com DDD',
          _estado(
            somenteDigitos(telefone).isEmpty
                ? null
                : somenteDigitos(telefone).length >= 10 &&
                      somenteDigitos(telefone).length <= 11,
          ),
        ),
    ];
  }

  static List<ItemVerificacao> veiculo({
    required TipoVeiculo tipo,
    required String placa,
    required int? cilindrada,
    required int? ano,
    required DateTime hoje,
  }) {
    if (!tipo.exigePlaca) {
      return const [
        ItemVerificacao(
          'Bicicleta não exige placa nem CNH',
          EstadoItem.ok,
        ),
      ];
    }
    final regras = RegrasEntrega.para(tipo);
    final itens = <ItemVerificacao>[
      ItemVerificacao(
        'Placa válida (modelo antigo ou Mercosul)',
        _estado(placa.trim().isEmpty ? null : placaValida(placa)),
      ),
    ];

    final minimoCc = regras.cilindradaMinima;
    if (minimoCc != null) {
      itens.add(
        ItemVerificacao(
          'Cilindrada de $minimoCc cc ou mais (parâmetro da cidade)',
          _estado(cilindrada == null ? null : cilindrada >= minimoCc),
        ),
      );
    }

    final maxAnos = regras.idadeMaximaVeiculo;
    if (maxAnos != null) {
      itens.add(
        ItemVerificacao(
          'Veículo com até $maxAnos anos (parâmetro da cidade)',
          _estado(ano == null ? null : hoje.year - ano <= maxAnos),
        ),
      );
    }
    return itens;
  }

  static List<ItemVerificacao> cnh({
    required TipoVeiculo tipo,
    required String numero,
    required String? categoria,
    required DateTime? primeiraHabilitacao,
    required DateTime? validade,
    required DateTime? nascimento,
    required bool ear,
    required bool cursoMotofrete,
    required DateTime hoje,
  }) {
    if (!tipo.exigeCnh) return const [];
    final regras = RegrasEntrega.para(tipo);
    final nomeVeiculo = tipo == TipoVeiculo.moto ? 'moto' : 'carro';
    final itens = <ItemVerificacao>[];

    itens.add(
      ItemVerificacao(
        'Idade mínima de ${regras.idadeMinima} anos para '
        '${tipo == TipoVeiculo.moto ? 'motofrete' : 'carro'}',
        _estado(
          nascimento == null
              ? null
              : anosCompletos(nascimento, hoje) >= regras.idadeMinima,
        ),
      ),
    );

    itens.add(
      ItemVerificacao(
        'Número da CNH com 11 dígitos e dígitos verificadores corretos',
        _estado(somenteDigitos(numero).isEmpty ? null : cnhValida(numero)),
      ),
    );

    itens.add(
      ItemVerificacao(
        'Categoria ${regras.categoriasCnh.join(' ou ')} para $nomeVeiculo',
        _estado(
          categoria == null ? null : regras.categoriasCnh.contains(categoria),
        ),
      ),
    );

    if (regras.anosHabilitacao > 0) {
      final anos = primeiraHabilitacao == null
          ? null
          : anosCompletos(primeiraHabilitacao, hoje);
      itens.add(
        ItemVerificacao(
          'Habilitado há ${regras.anosHabilitacao} anos ou mais'
          '${anos == null ? '' : ' ($anos anos)'}',
          _estado(anos == null ? null : anos >= regras.anosHabilitacao),
        ),
      );
    }

    if (validade == null) {
      itens.add(
        const ItemVerificacao(
          'Validade da CNH informada',
          EstadoItem.aguardando,
        ),
      );
    } else {
      final dias = diasAte(validade, hoje);
      if (dias < 0) {
        itens.add(const ItemVerificacao('CNH vencida', EstadoItem.bloqueia));
      } else if (dias < 30) {
        itens.add(
          ItemVerificacao(
            'CNH vence em $dias dias: renove logo',
            EstadoItem.revisao,
          ),
        );
      } else {
        itens.add(
          const ItemVerificacao('CNH dentro da validade', EstadoItem.ok),
        );
      }
    }

    itens.add(
      ItemVerificacao(
        'Observação EAR (exerce atividade remunerada) informada',
        _estado(ear, bloqueante: false),
      ),
    );

    if (tipo == TipoVeiculo.moto) {
      itens.add(
        ItemVerificacao(
          'Curso especializado de motofrete informado',
          _estado(cursoMotofrete, bloqueante: false),
        ),
      );
    }
    return itens;
  }
}
