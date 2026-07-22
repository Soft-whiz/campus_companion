/// Fill these in after creating your Supabase project — see
/// SUPABASE_SETUP.md for exactly where to find them
/// (Project Settings → API, in your Supabase dashboard).
///
/// The "anon" key is safe to ship inside the compiled app — it's a public
/// key by design. What actually protects your data is Row Level Security
/// (see schema.sql), not keeping this key secret.
class SupabaseConfig {
  static const String url = 'https://fzfqgrshciatcwsxihip.supabase.co';
  static const String anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZ6ZnFncnNoY2lhdGN3c3hpaGlwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQ3MDA5NTcsImV4cCI6MjEwMDI3Njk1N30.NzLPY7P0Qpw79jNdOs6bqBgtXUuP6CvuJrXGoiefWYo';
}
