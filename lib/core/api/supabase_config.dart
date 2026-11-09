/// Configuração do Supabase (apenas autenticação; os dados vêm da API).
///
/// A chave publicável é pública por projeto: quem protege os dados é a API e o
/// RLS do banco. A `service_role` e a senha do banco NUNCA entram no app.
///
///   flutter run --dart-define=SUPABASE_KEY=sb_publishable_...
class SupabaseConfig {
  SupabaseConfig._();

  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://lrskgssvgyepmzehxwgr.supabase.co',
  );

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_KEY',
    defaultValue: 'sb_publishable_YX-NIPZyEw8i_J3HAE8AcA_CP_lU8ro',
  );
}
