import 'package:flutter/foundation.dart';
import '../../data/autenticacao_service.dart';

/// Estado das telas de login e de ativação: carregando e mensagem de erro.
class AuthProvider extends ChangeNotifier {
  AuthProvider({required AutenticacaoService servico}) : _servico = servico;

  final AutenticacaoService _servico;

  bool carregando = false;
  String? erro;

  Future<bool> entrar(String email, String senha) =>
      _executar(() => _servico.entrar(email, senha));

  Future<bool> ativarConta({
    required String email,
    required String codigo,
    required String senha,
  }) => _executar(
    () => _servico.ativarConta(email: email, codigo: codigo, senha: senha),
  );

  Future<void> sair() => _servico.sair();

  /// Limpa a mensagem ao abrir uma tela de login.
  void limparErro() {
    if (erro == null) return;
    erro = null;
    notifyListeners();
  }

  Future<bool> _executar(Future<void> Function() acao) async {
    carregando = true;
    erro = null;
    notifyListeners();
    try {
      await acao();
      return true;
    } catch (e) {
      erro = e.toString();
      return false;
    } finally {
      carregando = false;
      notifyListeners();
    }
  }
}
