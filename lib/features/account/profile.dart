import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Profile {
  final String name;
  final String phone;
  final String email;

  const Profile({this.name = '', this.phone = '', this.email = ''});

  /// A user counts as registered once they have a name and a phone number.
  bool get isRegistered => name.trim().isNotEmpty && phone.trim().isNotEmpty;
}

final profile = ValueNotifier<Profile>(const Profile());

Future<void> loadProfile() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    profile.value = Profile(
      name: prefs.getString('profile_name') ?? '',
      phone: prefs.getString('profile_phone') ?? '',
      email: prefs.getString('profile_email') ?? '',
    );
  } catch (_) {}
}

Future<void> saveProfile(Profile value) async {
  profile.value = value;
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_name', value.name);
    await prefs.setString('profile_phone', value.phone);
    await prefs.setString('profile_email', value.email);
  } catch (_) {}
}

Future<void> clearProfile() => saveProfile(const Profile());
