import 'dart:io';

import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DeviceService {
  // Ambil foto lalu salin ke folder aplikasi biar tidak hilang
  static Future<String?> ambilFoto(ImageSource source) async {
    final x = await ImagePicker()
        .pickImage(source: source, maxWidth: 1024, imageQuality: 80);
    if (x == null) return null; // pengguna batal

    final folder = await getDatabasesPath();
    await Directory(folder).create(recursive: true);
    final tujuan =
        join(folder, 'foto_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await File(x.path).copy(tujuan);
    return tujuan;
  }

  static Future<Position> ambilLokasi() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw Exception('GPS tidak aktif. Nyalakan lokasi.');
    }
    var izin = await Geolocator.checkPermission();
    if (izin == LocationPermission.denied) {
      izin = await Geolocator.requestPermission();
    }
    if (izin == LocationPermission.denied) {
      throw Exception('Izin lokasi ditolak.');
    }
    if (izin == LocationPermission.deniedForever) {
      throw Exception('Izin ditolak permanen. Ubah di Pengaturan.');
    }
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
  }
}
