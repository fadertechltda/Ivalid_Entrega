import 'package:supabase_flutter/supabase_flutter.dart';

/// Atalhos para a sessão do Supabase Auth.
class Sessao {
  Sessao._();

  static GoTrueClient get auth => Supabase.instance.client.auth;

  /// Verdadeiro quando há uma sessão salva no aparelho.
  static bool get logado => auth.currentSession != null;

  static Stream<AuthState> get mudancas => auth.onAuthStateChange;
}
