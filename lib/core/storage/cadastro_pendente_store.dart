import 'package:shared_preferences/shared_preferences.dart';

/// Guarda no aparelho o protocolo do cadastro enviado, para o app voltar à
/// tela "aguardando aprovação" depois de fechado.
///
/// O protocolo é um identificador aleatório que só serve para consultar a
/// situação do pedido (aprovado, em análise ou recusado). Não dá acesso a
/// nenhum dado pessoal, por isso fica em preferências comuns, não no
/// armazenamento seguro de credenciais.
class CadastroPendenteStore {
  static const String _chave = 'cadastro_pendente_protocolo';

  Future<String?> ler() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final valor = prefs.getString(_chave);
      return (valor == null || valor.isEmpty) ? null : valor;
    } catch (_) {
      return null;
    }
  }

  Future<void> salvar(String protocolo) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_chave, protocolo);
    } catch (_) {
      // Sem armazenamento o app só não lembra a tela; o cadastro já foi enviado.
    }
  }

  Future<void> limpar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_chave);
    } catch (_) {}
  }
}
