import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/belanja_provider.dart';
import '../widgets/bantuan.dart';
import 'form_page.dart';

class DetailPage extends StatelessWidget {
  final int id;
  const DetailPage({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final cocok =
        context.watch<BelanjaProvider>().items.where((b) => b.id == id);
    if (cocok.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Barang sudah dihapus')),
      );
    }
    final b = cocok.first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Barang'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () =>
                Navigator.push(context, transisi(FormPage(lama: b))),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              final terhapus = await hapusBarang(context, b);
              if (terhapus && context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (b.fotoPath != null)
            Image.file(
              File(b.fotoPath!),
              height: 250,
              errorBuilder: (context, error, stack) =>
                  const Text('Foto tidak ditemukan'),
            )
          else
            const Icon(Icons.image_not_supported, size: 100),
          const SizedBox(height: 16),
          Text(b.nama, style: Theme.of(context).textTheme.headlineSmall),
          SwitchListTile(
            title: const Text('Sudah dibeli'),
            value: b.sudahDibeli,
            onChanged: (v) => tandaiBarang(context, b, v),
          ),
          ListTile(
            leading: const Icon(Icons.location_on),
            title: Text(
              b.lat == null
                  ? 'Lokasi belum diisi'
                  : '${b.lat!.toStringAsFixed(6)}, '
                      '${b.lng!.toStringAsFixed(6)}',
            ),
          ),
        ],
      ),
    );
  }
}
