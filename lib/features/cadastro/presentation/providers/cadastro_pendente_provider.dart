import 'package:flutter/foundation.dart';
import '../../../../core/storage/cadastro_pendente_store.dart';

/// Protocolo do cadastro enviado e ainda sem conta ativada.
///
/// Enquanto houver protocolo, o app abre direto na tela "aguardando aprovação".
class CadastroPendenteProvider extends ChangeNotifier {
  CadastroPendenteProvider(this._store);

  final CadastroPendenteStore _store;

  String? protocolo;

  /// Falso até terminar de ler o aparelho (evita piscar as boas-vindas).
  bool carregado = false;

  Future<void> carregar() async {
    protocolo = await _store.ler();
    carregado = true;
    notifyListeners();
  }

  Future<void> definir(String novo) async {
    protocolo = novo;
    notifyListeners();
    await _store.salvar(novo);
  }

  Future<void> limpar() async {
    if (protocolo == null) return;
    protocolo = null;
    notifyListeners();
    await _store.limpar();
  }
}
