import 'dart:math';

import 'package:flutter/foundation.dart';
import '../../../entregador/data/entregador_repository.dart';
import '../../../entregador/domain/cadastro_envio.dart';
import '../../../entregador/domain/prova_de_vida.dart';
import '../../../entregador/domain/tipo_veiculo.dart';
import '../../domain/item_verificacao.dart';
import '../../domain/tipo_foto.dart';
import '../../domain/verificador_cadastro.dart';
import 'cadastro_pendente_provider.dart';

enum EstadoSelfie { inicial, executando, concluida }

/// Estado do cadastro do entregador parceiro, do passo "Dados" até o envio.
class CadastroProvider extends ChangeNotifier {
  CadastroProvider({
    required EntregadorRepository repositorio,
    required ProvaDeVidaService provaDeVida,
    required CadastroPendenteProvider pendente,
    DateTime Function()? relogio,
  }) : _repositorio = repositorio,
       _provaDeVida = provaDeVida,
       _pendente = pendente,
       _relogio = relogio ?? DateTime.now;

  final EntregadorRepository _repositorio;
  final ProvaDeVidaService _provaDeVida;
  final CadastroPendenteProvider _pendente;
  final DateTime Function() _relogio;
  final Random _sorteio = Random();
  bool _descartado = false;

  DateTime get hoje => _relogio();

  // ─── Dados pessoais ───
  String nome = '';
  String cpf = '';
  String email = '';
  String telefone = '';
  DateTime? nascimento;

  /// Consentimento LGPD para analisar os dados enviados.
  bool aceiteLgpd = false;

  // ─── Veículo ───
  TipoVeiculo veiculo = TipoVeiculo.moto;
  String placa = '';
  int cilindrada = 150;
  int? anoVeiculo;

  // ─── CNH ───
  String cnhNumero = '';
  String categoria = 'A';
  DateTime? primeiraHabilitacao;
  DateTime? validadeCnh;
  bool ear = false;
  bool cursoMotofrete = false;

  // ─── Fotos e selfie ───
  final Set<TipoFoto> fotos = {};
  bool consentimentoImagem = false;
  EstadoSelfie estadoSelfie = EstadoSelfie.inicial;
  List<DesafioFacial> desafios = const [DesafioFacial.olharCamera];
  int passoSelfie = -1;
  double? semelhanca;

  // ─── Envio ───
  bool enviando = false;
  String? erro;

  /// Aplica uma mudança nos campos e avisa as telas.
  void atualizar(VoidCallback mudanca) {
    mudanca();
    notifyListeners();
  }

  void escolherVeiculo(TipoVeiculo novo) {
    if (novo == veiculo) return;
    veiculo = novo;
    // Categoria padrão de cada veículo; bicicleta não usa CNH.
    categoria = novo == TipoVeiculo.carro ? 'B' : 'A';
    fotos.clear();
    notifyListeners();
  }

  // ─── Verificações (regras de negócio) ───
  List<ItemVerificacao> get itensDados => VerificadorCadastro.dados(
    nome: nome,
    cpf: cpf,
    nascimento: nascimento,
    hoje: hoje,
    email: email,
    telefone: telefone,
  );

  List<ItemVerificacao> get itensVeiculo => VerificadorCadastro.veiculo(
    tipo: veiculo,
    placa: placa,
    cilindrada: cilindrada,
    ano: anoVeiculo,
    hoje: hoje,
  );

  List<ItemVerificacao> get itensCnh => VerificadorCadastro.cnh(
    tipo: veiculo,
    numero: cnhNumero,
    categoria: categoria,
    primeiraHabilitacao: primeiraHabilitacao,
    validade: validadeCnh,
    nascimento: nascimento,
    ear: ear,
    cursoMotofrete: cursoMotofrete,
    hoje: hoje,
  );

  // ─── Fotos ───
  /// Fotos exigidas: bicicleta só o documento; moto e carro, CNH e CRLV.
  Set<TipoFoto> get fotosExigidas => veiculo == TipoVeiculo.bicicleta
      ? {TipoFoto.frente}
      : {TipoFoto.frente, TipoFoto.verso, TipoFoto.crlv};

  bool get fotosCompletas => fotos.containsAll(fotosExigidas);

  /// Simula a captura (a câmera real entra junto da leitura do documento).
  void alternarFoto(TipoFoto tipo) {
    if (!fotos.remove(tipo)) fotos.add(tipo);
    notifyListeners();
  }

  // ─── Selfie com prova de vida ───
  List<DesafioFacial> _sortearDesafios() {
    final restantes = DesafioFacial.values
        .where((d) => d != DesafioFacial.olharCamera)
        .toList()
      ..shuffle(_sorteio);
    return [DesafioFacial.olharCamera, ...restantes.take(2)];
  }

  bool get executandoSelfie => estadoSelfie == EstadoSelfie.executando;

  /// Gesto pedido agora, ou `null` fora da verificação.
  DesafioFacial? get desafioAtual =>
      passoSelfie >= 0 && passoSelfie < desafios.length
      ? desafios[passoSelfie]
      : null;

  double get progressoSelfie {
    if (estadoSelfie == EstadoSelfie.concluida) return 1;
    if (passoSelfie < 0) return 0;
    return passoSelfie / desafios.length;
  }

  Future<void> iniciarProvaDeVida() async {
    if (!consentimentoImagem || executandoSelfie) return;
    desafios = _sortearDesafios();
    estadoSelfie = EstadoSelfie.executando;
    passoSelfie = 0;
    notifyListeners();

    final resultado = await _provaDeVida.executar(
      desafios,
      aoMudarPasso: (i) {
        if (_descartado) return;
        passoSelfie = i;
        notifyListeners();
      },
      cancelado: () => _descartado,
    );
    if (_descartado) return;

    passoSelfie = -1;
    if (resultado.aprovado) {
      semelhanca = resultado.semelhanca;
      estadoSelfie = EstadoSelfie.concluida;
    } else {
      estadoSelfie = EstadoSelfie.inicial;
      erro = 'Não foi possível confirmar seu rosto. Tente de novo.';
    }
    notifyListeners();
  }

  // ─── Envio para análise ───
  Future<bool> enviarParaAnalise() async {
    final nasc = nascimento;
    if (nasc == null) return false;
    enviando = true;
    erro = null;
    notifyListeners();
    try {
      final exigeVeiculo = veiculo.exigePlaca;
      final protocolo = await _repositorio.enviarCadastro(
        CadastroEnvio(
          nome: nome.trim(),
          cpf: cpf,
          email: email,
          telefone: telefone,
          aceiteLgpd: aceiteLgpd,
          nascimento: nasc,
          veiculo: veiculo,
          placa: exigeVeiculo ? placa : null,
          cilindrada: veiculo == TipoVeiculo.moto ? cilindrada : null,
          anoVeiculo: veiculo == TipoVeiculo.moto ? anoVeiculo : null,
          cnhNumero: veiculo.exigeCnh ? cnhNumero : null,
          cnhCategoria: veiculo.exigeCnh ? categoria : null,
          cnhPrimeiraHabilitacao: veiculo.exigeCnh ? primeiraHabilitacao : null,
          cnhValidade: veiculo.exigeCnh ? validadeCnh : null,
          ear: ear,
          cursoMotofrete: cursoMotofrete,
          pendenciasParaRevisao: itensCnh.pendenciasParaRevisao,
          semelhanca: semelhanca,
        ),
      );
      // Lembra o pedido no aparelho: o app volta à tela "aguardando aprovação".
      await _pendente.definir(protocolo);
      enviando = false;
      notifyListeners();
      return true;
    } on EntregadorException catch (e) {
      erro = e.message;
    } catch (_) {
      erro = 'Não foi possível enviar seu cadastro. Tente novamente.';
    }
    enviando = false;
    notifyListeners();
    return false;
  }

  void limparErro() {
    if (erro == null) return;
    erro = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }
}
