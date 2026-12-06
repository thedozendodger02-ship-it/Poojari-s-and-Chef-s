/// Supabase connection, passed at build time:
///   flutter run --dart-define=SUPABASE_URL=https://xyz.supabase.co \
///               --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_...
/// Without them the app runs on sample data (demo mode).
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
/// The public app key (Project Settings → API Keys). Never put the secret key here.
const supabasePublishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
bool get hasBackend => supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;

/// Localities offered at sign-up; rival bidders appear as "Family in `locality`".
const kadapaLocalities = [
  'Ravindra Nagar', 'Nagarajupet', 'Maruthi Nagar', 'Yerramukkapalli',
  'Prakash Nagar', 'NGO Colony', 'Co-operative Colony', 'Shankarapuram',
  'Akkayapalli', 'Chinna Chowk', 'Other',
];

/// Shown in Account → Help. Replace with the real support number before launch.
const supportPhone = String.fromEnvironment('SUPPORT_PHONE', defaultValue: '+91 00000 00000');
