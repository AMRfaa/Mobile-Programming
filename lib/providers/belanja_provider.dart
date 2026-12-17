import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/belanja.dart';
import '../services/api_service.dart';
import '../services/belanja_db.dart';

class BelanjaProvider extends ChangeNotifier {
  final _db = BelanjaDb.instance;
  final _api = ApiService();

  List<Belanja> items = [];
  bool loading = false;
  String? error;

  Future<void> muat() async {
    loading = true;
    error = null;
    notifyListeners();

    // Ambil dari API cuma sekali, setelah itu pakai database
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!(prefs.getBool('sudahAmbilApi') ?? false)) {
        await _db.insertSemua(await _api.ambilAwal());
        await prefs.setBool('sudahAmbilApi', true);
      }
    } catch (e) {
      error = 'Gagal ambil data dari internet. Cek koneksi kamu.';
    }

    try {
      items = await _db.getAll();
    } catch (e) {
      error = 'Gagal membaca database.';
    }
    loading = false;
    notifyListeners();
  }

  Future<void> _segarkan() async {
    items = await _db.getAll();
    notifyListeners();
  }

  // Hasil true kalau POST ke server berhasil
  Future<bool> tambah(Belanja b) async {
    var terkirim = true;
    try {
      await _api.kirim(b);
    } catch (e) {
      terkirim = false;
    }
    await _db.insert(b); // tetap disimpan di HP
    await _segarkan();
    return terkirim;
  }

  Future<void> ubah(Belanja b) async {
    await _db.update(b);
    await _segarkan();
  }

  Future<bool> tandai(Belanja b, bool sudah) async {
    await ubah(b.copyWith(sudahDibeli: sudah));
    try {
      await _api.tandai(b.id!, sudah);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> hapus(int id) async {
    await _db.delete(id);
    await _segarkan();
  }
}
