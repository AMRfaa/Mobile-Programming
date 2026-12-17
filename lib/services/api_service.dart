import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/belanja.dart';

class ApiService {
  static const _base = 'https://jsonplaceholder.typicode.com';
  static const _batas = Duration(seconds: 10);
  static const _header = {'Content-Type': 'application/json; charset=UTF-8'};

  // GET: data awal
  Future<List<Belanja>> ambilAwal() async {
    final res =
        await http.get(Uri.parse('$_base/todos?_limit=10')).timeout(_batas);
    if (res.statusCode != 200) throw Exception('GET gagal ${res.statusCode}');
    final data = jsonDecode(res.body) as List;
    const contoh = [
      'Beras 5 kg', 'Telur 1 kg', 'Minyak goreng', 'Gula pasir',
      'Sabun mandi', 'Mie instan', 'Kopi bubuk', 'Pasta gigi',
      'Susu UHT', 'Bawang merah',
    ];
    return List.generate(data.length, (i) {
      final b = Belanja.fromJson(data[i] as Map<String, dynamic>);
      return Belanja(
        id: b.id,
        nama: contoh[i % contoh.length],
        sudahDibeli: b.sudahDibeli,
      );
    });
  }

  // POST: tambah data
  Future<void> kirim(Belanja b) async {
    final res = await http
        .post(Uri.parse('$_base/todos'),
            headers: _header, body: jsonEncode(b.toJson()))
        .timeout(_batas);
    if (res.statusCode != 201) throw Exception('POST gagal ${res.statusCode}');
  }

  // PATCH: tandai sudah/belum dibeli
  Future<void> tandai(int id, bool sudah) async {
    // JSONPlaceholder cuma punya id 1 sampai 200
    final idApi = id <= 200 ? id : 1;
    final res = await http
        .patch(Uri.parse('$_base/todos/$idApi'),
            headers: _header, body: jsonEncode({'completed': sudah}))
        .timeout(_batas);
    if (res.statusCode != 200) throw Exception('PATCH gagal ${res.statusCode}');
  }
}
