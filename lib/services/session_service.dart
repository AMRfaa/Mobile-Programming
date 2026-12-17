import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  // Password tidak disimpan mentah, cuma hash-nya
  String _hash(String teks) => sha256.convert(utf8.encode(teks)).toString();

  Future<void> daftar(String nama, String email, String password) async {
    final p = await _prefs;
    await p.setString('nama', nama);
    await p.setString('email', email.toLowerCase());
    await p.setString('passwordHash', _hash(password));
  }

  Future<bool> login(String email, String password) async {
    final p = await _prefs;
    final cocok = p.getString('email') == email.toLowerCase() &&
        p.getString('passwordHash') == _hash(password);
    if (cocok) await p.setBool('isLoggedIn', true);
    return cocok;
  }

  // Logout tidak menghapus akun, cuma status login
  Future<void> logout() async => (await _prefs).setBool('isLoggedIn', false);

  Future<bool> sudahLogin() async =>
      (await _prefs).getBool('isLoggedIn') ?? false;
  Future<String> nama() async => (await _prefs).getString('nama') ?? '';
  Future<String> email() async => (await _prefs).getString('email') ?? '';

  Future<bool> temaGelap() async => (await _prefs).getBool('gelap') ?? false;
  Future<void> simpanTema(bool gelap) async =>
      (await _prefs).setBool('gelap', gelap);

  Future<String?> fotoProfil() async => (await _prefs).getString('photoPath');
  Future<void> simpanFotoProfil(String path) async =>
      (await _prefs).setString('photoPath', path);
}
