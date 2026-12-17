import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/belanja_provider.dart';
import '../widgets/bantuan.dart';
import 'detail_page.dart';

enum FilterBelanja { semua, belum, sudah }

class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});
  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  FilterBelanja _filter = FilterBelanja.semua;

  @override
  Widget build(BuildContext context) {
    final data = context.watch<BelanjaProvider>();
    final daftar = data.items.where((b) {
      switch (_filter) {
        case FilterBelanja.belum:
          return !b.sudahDibeli;
        case FilterBelanja.sudah:
          return b.sudahDibeli;
        case FilterBelanja.semua:
          return true;
      }
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Belanja')),
      body: Column(
        children: [
          SegmentedButton<FilterBelanja>(
            segments: const [
              ButtonSegment(value: FilterBelanja.semua, label: Text('Semua')),
              ButtonSegment(value: FilterBelanja.belum, label: Text('Belum')),
              ButtonSegment(value: FilterBelanja.sudah, label: Text('Sudah')),
            ],
            selected: {_filter},
            onSelectionChanged: (v) => setState(() => _filter = v.first),
          ),
          if (data.error != null)
            ListTile(
              leading: const Icon(Icons.wifi_off),
              title: Text(data.error!),
              trailing: TextButton(
                onPressed: () => context.read<BelanjaProvider>().muat(),
                child: const Text('Coba lagi'),
              ),
            ),
          Expanded(
            child: data.loading
                ? const Center(child: CircularProgressIndicator())
                : daftar.isEmpty
                    ? const Center(child: Text('Belum ada barang.'))
                    : ListView.builder(
                        itemCount: daftar.length,
                        itemBuilder: (context, i) {
                          final b = daftar[i];
                          return Card(
                            child: ListTile(
                              leading: Checkbox(
                                value: b.sudahDibeli,
                                onChanged: (v) =>
                                    tandaiBarang(context, b, v ?? false),
                              ),
                              title: Text(
                                b.nama,
                                style: TextStyle(
                                  decoration: b.sudahDibeli
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => hapusBarang(context, b),
                              ),
                              onTap: () => Navigator.push(
                                  context, transisi(DetailPage(id: b.id!))),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
