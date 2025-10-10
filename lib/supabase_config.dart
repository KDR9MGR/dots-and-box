import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String projectUrl = 'https://xilmdqoqsvbvzrbpaviq.supabase.co';
  static const String anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhpbG1kcW9xc3ZidnpyYnBhdmlxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjAxMDk2MjQsImV4cCI6MjA3NTY4NTYyNH0.zR5X_KVW9bHcOe2vpIt5SsFGjk6D6tHf6Rj3pT8Yjsg';
  
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: projectUrl,
      anonKey: anonKey,
    );
  }
  
  static SupabaseClient get client => Supabase.instance.client;
}