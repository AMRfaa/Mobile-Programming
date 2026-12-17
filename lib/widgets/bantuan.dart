import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/belanja.dart';
import '../providers/belanja_provider.dart';

// Animasi pindah halaman: geser + fade
Route<T> transisi<T>(Widget halaman) => PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, animasi, kedua) => halaman,
      transitionsBuilder: (context, animasi, kedua, child) => FadeTransition(
        opacity: animasi,
        child: SlideTransition(
          position: Tween(begin: const Offset(0.25, 0), end: Offset.zero)
              .animate(
                  CurvedAnimation(parent: animasi, curve: Curves.easeOut)),
          child: child,
        ),
      ),
    );

void pesan(BuildContext context, String teks) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
}

Future<ImageSource?> pilihSumber(BuildContext context) =>
    showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(children: [
          ListTile(
            leading: const Icon(Icons.photo_camera),
            title: const Text('Ambil dari kamera'),
            onTap: () => Navigator.pop(ctx, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text('Pilih dari galeri'),
            onTap: () => Navigator.pop(ctx, ImageSource.gallery),
          ),
        ]),
      ),
    );

Future<void> tandaiBarang(BuildContext context, Belanja b, bool sudah) async {
  final ok = await context.read<BelanjaProvider>().tandai(b, sudah);
  if (!ok && context.mounted) {
    pesan(context, 'Tersimpan di HP, tapi server gagal dihubungi.');
  }
}

// Hasil true kalau barang jadi dihapus
Future<bool> hapusBarang(BuildContext context, Belanja b) async {
  final provider = context.read<BelanjaProvider>();
  final yakin = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Hapus barang?'),
      content: Text(b.nama),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal')),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus')),
      ],
    ),
  );
  if (yakin != true) return false;
  await provider.hapus(b.id!);
  return true;
}
