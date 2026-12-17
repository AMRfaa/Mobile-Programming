import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/belanja_provider.dart';
import '../services/notif_service.dart';
import 'beranda_page.dart';
import 'form_page.dart';
import 'profil_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});
  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<BelanjaProvider>().muat();
      await NotifService.mintaIzin();
    });
  }

  @override
  Widget build(BuildContext context) {
    final halaman = [
      const BerandaPage(),
      FormPage(selesai: () => setState(() => _index = 0)),
      const ProfilPage(),
    ];
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: KeyedSubtree(key: ValueKey(_index), child: halaman[_index]),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle), label: 'Tambah'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
