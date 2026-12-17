import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/belanja.dart';
import '../providers/belanja_provider.dart';
import '../services/device_service.dart';
import '../services/notif_service.dart';
import '../widgets/bantuan.dart';

// Dipakai untuk tambah (lama == null) dan edit
class FormPage extends StatefulWidget {
  final Belanja? lama;
  final VoidCallback? selesai;
  const FormPage({super.key, this.lama, this.selesai});
  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _form = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.lama?.nama);
  late bool _sudah = widget.lama?.sudahDibeli ?? false;
  late String? _foto = widget.lama?.fotoPath;
  late double? _lat = widget.lama?.lat;
  late double? _lng = widget.lama?.lng;
  bool _menyimpan = false;
  bool _mencari = false;

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  Future<void> _ambilFoto() async {
    final sumber = await pilihSumber(context);
    if (sumber == null) return;
    try {
      final path = await DeviceService.ambilFoto(sumber);
      if (path != null && mounted) setState(() => _foto = path);
    } catch (e) {
      if (mounted) pesan(context, 'Tidak bisa mengambil foto');
    }
  }

  Future<void> _ambilLokasi() async {
    setState(() => _mencari = true);
    try {
      final pos = await DeviceService.ambilLokasi();
      if (!mounted) return;
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
      });
    } catch (e) {
      if (!mounted) return;
      pesan(
        context,
        e is TimeoutException
            ? 'Lokasi terlalu lama didapat. Coba lagi.'
            : e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) setState(() => _mencari = false);
    }
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _menyimpan = true);
    final provider = context.read<BelanjaProvider>();
    final barang = Belanja(
      id: widget.lama?.id,
      nama: _nama.text.trim(),
      sudahDibeli: _sudah,
      fotoPath: _foto,
      lat: _lat,
      lng: _lng,
    );
    try {
      if (widget.lama == null) {
        final terkirim = await provider.tambah(barang);
        try {
          await NotifService.tampil('Barang ditambahkan', barang.nama);
        } catch (e) {
          debugPrint('Notifikasi gagal: $e');
        }
        if (!mounted) return;
        pesan(
          context,
          terkirim
              ? 'Berhasil disimpan'
              : 'Server gagal dihubungi, data tetap disimpan di HP',
        );
        widget.selesai?.call();
      } else {
        await provider.ubah(barang);
        if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) pesan(context, 'Gagal menyimpan. Coba lagi.');
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.lama == null ? 'Tambah Barang' : 'Edit Barang')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nama,
              decoration: const InputDecoration(labelText: 'Nama barang'),
              validator: (v) => v == null || v.trim().length < 3
                  ? 'Minimal 3 karakter'
                  : null,
            ),
            SwitchListTile(
              title: const Text('Sudah dibeli'),
              value: _sudah,
              onChanged: (v) => setState(() => _sudah = v),
            ),
            if (_foto != null) Image.file(File(_foto!), height: 180),
            OutlinedButton.icon(
              onPressed: _ambilFoto,
              icon: const Icon(Icons.photo_camera),
              label: const Text('Foto barang'),
            ),
            OutlinedButton.icon(
              onPressed: _mencari ? null : _ambilLokasi,
              icon: const Icon(Icons.my_location),
              label: Text(_mencari ? 'Mencari lokasi...' : 'Lokasi toko'),
            ),
            if (_lat != null)
              Text(
                'Lokasi: ${_lat!.toStringAsFixed(6)}, '
                '${_lng!.toStringAsFixed(6)}',
              ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _menyimpan ? null : _simpan,
              child: _menyimpan
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
