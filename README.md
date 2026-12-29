# Zapp Shop

## Supabase setup

1. Create a Supabase project.
2. In the Supabase SQL Editor, run [`supabase/schema.sql`](./supabase/schema.sql)
   to create the per-user cart table and its Row Level Security policies.
3. Copy the project URL and the project's publishable/anon key from the
   Supabase dashboard.
4. Run the app with those values supplied at build/run time:

   ```powershell
   flutter run --dart-define=SUPABASE_URL="ini isi dari supabase juga pokonya "
    --dart-define=SUPABASE_ANON_KEY="ini diisi api url dari supabase"
   ```

   The same `--dart-define` values must be supplied when building a release.
   Never put a Supabase `service_role` key in the Flutter app.
5. Create an account on the login screen, then sign in. If email confirmation is
   enabled in Supabase Auth, confirm the registration email before signing in.

The app loads the signed-in user's cart from Supabase and saves cart changes
there. Signing out clears only the in-memory view; it does not delete the
server-side cart. Order history remains a local checkout simulation.
