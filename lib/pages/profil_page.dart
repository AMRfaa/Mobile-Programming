import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../providers/belanja_provider.dart';
import '../services/device_service.dart';
import '../services/notif_service.dart';
import '../services/session_service.dart';
import '../widgets/bantuan.dart';
import 'login_page.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});
  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  final _session = SessionService();
  String _nama = '';
  String _email = '';
  String? _foto;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final nama = await _session.nama();
    final email = await _session.email();
    final foto = await _session.fotoProfil();
    if (!mounted) return;
    setState(() {
      _nama = nama;
      _email = email;
      _foto = foto != null && File(foto).existsSync() ? foto : null;
    });
  }

  Future<void> _gantiFoto() async {
    final sumber = await pilihSumber(context);
    if (sumber == null) return;
    try {
      final path = await DeviceService.ambilFoto(sumber);
      if (path == null) return;
      await _session.simpanFotoProfil(path);
      if (mounted) setState(() => _foto = path);
    } catch (e) {
      if (mounted) pesan(context, 'Tidak bisa mengambil foto');
    }
  }

  Future<void> _ingatkan() async {
    final sisa = context
        .read<BelanjaProvider>()
        .items
        .where((b) => !b.sudahDibeli)
        .length;
    try {
      await NotifService.tampil(
          'Jangan lupa belanja', '$sisa barang belum dibeli');
    } catch (e) {
      if (mounted) pesan(context, 'Notifikasi gagal ditampilkan');
    }
  }

  Future<void> _logout() async {
    await _session.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
        context, transisi(const LoginPage()), (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: GestureDetector(
              onTap: _gantiFoto,
              child: CircleAvatar(
                radius: 56,
                backgroundImage: _foto != null ? FileImage(File(_foto!)) : null,
                child: _foto == null
                    ? const Icon(Icons.add_a_photo, size: 36)
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(child: Text(_nama, style: const TextStyle(fontSize: 20))),
          Center(child: Text(_email)),
          const SizedBox(height: 24),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: temaGelap.value,
            onChanged: (v) {
              setState(() => temaGelap.value = v);
              _session.simpanTema(v);
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('Ingatkan saya belanja'),
            onTap: _ingatkan,
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: _logout,
          ),
        ],
      ),
    );
  }
}
