import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static final client = Supabase.instance.client;

  // Sign Up and insert extra profile info
  static Future<void> signUpWithProfile(
    String email, String password, String name, String phone) async {
    final response = await client.auth.signUp(email: email, password: password);

    final user = response.user;

    if (user == null) {
      // Signup went through but needs email confirmation
      throw 'Registration successful. Please check your email to confirm your account.';
    }

    // Only insert into 'profiles' if user is available (may not be if email not confirmed)
    await client.from('profiles').insert({
      'id': user.id,
      'display_name': name,
      'phone': phone,
      'email': email,
    });
  }

  // Sign In
  static Future<void> signIn(String email, String password) async {
    await client.auth.signInWithPassword(email: email, password: password);
    final user = client.auth.currentUser;
    if (user == null) throw 'Login failed';
  }

  // Send password reset email
  static Future<void> resetPassword(String email) async {
    await client.auth.resetPasswordForEmail(email);
  }

  // Update Profile
  static Future<void> updateProfile({
    String? displayName,
    String? phone,
  }) async {
    final user = client.auth.currentUser;
    if (user == null) throw 'No user logged in';

    final updateData = <String, dynamic>{};
    
    if (displayName != null) {
      updateData['display_name'] = displayName;
    }
    
    if (phone != null) {
      updateData['phone'] = phone;
    }

    if (updateData.isEmpty) {
      throw 'No data to update';
    }

    updateData['updated_at'] = DateTime.now().toIso8601String();

    await client.from('profiles').update(updateData).eq('id', user.id);
  }

  // Get Profile Data
  static Future<Map<String, dynamic>> getProfile() async {
    final user = client.auth.currentUser;
    if (user == null) throw 'No user logged in';

    final response = await client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .single();

    return response;
  }

  // Sign Out
  static Future<void> signOut() async {
    await client.auth.signOut();
  }
}