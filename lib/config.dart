import 'package:supabase_flutter/supabase_flutter.dart';

// Paste the values from your Supabase project (Project Settings > API).
// Use ONLY the public key (called "anon" or "publishable" key).
// Never put the "service_role" or "secret" key in the app.
const supabaseUrl = 'YOUR_SUPABASE_URL';
const supabaseAnonKey = 'YOUR_SUPABASE_PUBLIC_KEY';

// Demo account, created by hand in Supabase (see README).
const demoEmail = 'demo@mozaic.app';
const demoPassword = 'MozaicDemo2026!';

SupabaseClient get supabase => Supabase.instance.client;
