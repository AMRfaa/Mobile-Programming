import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/login_page.dart';
import 'pages/main_page.dart';
import 'providers/belanja_provider.dart';
import 'services/notif_service.dart';
import 'services/session_service.dart';

// Status dark mode, dipakai juga di halaman profil
final temaGelap = ValueNotifier<bool>(false);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await NotifService.init();
  } catch (e) {
    debugPrint('Notifikasi gagal disiapkan: $e');
  }
  final session = SessionService();
  final masuk = await session.sudahLogin();
  temaGelap.value = await session.temaGelap();

  runApp(
    ChangeNotifierProvider(
      create: (_) => BelanjaProvider(),
      child: MyApp(masuk: masuk),
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool masuk;
  const MyApp({super.key, required this.masuk});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: temaGelap,
      builder: (context, gelap, _) => MaterialApp(
        title: 'Daftar Belanja',
        debugShowCheckedModeBanner: false,
        theme: buatTema(Brightness.light),
        darkTheme: buatTema(Brightness.dark),
        themeMode: gelap ? ThemeMode.dark : ThemeMode.light,
        home: masuk ? const MainPage() : const LoginPage(),
      ),
    );
  }
}

// Tema Power Purple
ThemeData buatTema(Brightness mode) {
  final gelap = mode == Brightness.dark;
  const aubergine = Color(0xFF312335);
  const royal = Color(0xFF5B2655);
  const rose = Color(0xFFF2D0C4);
  const offWhite = Color(0xFFEBE7E0);

  final latar = gelap ? const Color(0xFF231826) : offWhite;
  final kartu = gelap ? aubergine : const Color(0xFFF7F5F1);
  final teks = gelap ? offWhite : aubergine;
  final utama = gelap ? rose : royal;

  final warna = ColorScheme.fromSeed(seedColor: royal, brightness: mode).copyWith(
    primary: utama,
    onPrimary: gelap ? aubergine : Colors.white,
    secondaryContainer: gelap ? royal : rose,
    onSecondaryContainer: gelap ? offWhite : aubergine,
    surface: latar,
    onSurface: teks,
  );

  return ThemeData(
    colorScheme: warna,
    scaffoldBackgroundColor: latar,
    appBarTheme: AppBarTheme(
      backgroundColor: latar,
      foregroundColor: teks,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: 'serif',
        fontSize: 22,
        color: teks,
      ),
    ),
    cardTheme: CardThemeData(
      color: kartu,
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: utama.withValues(alpha: 0.2)),
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: kartu,
      elevation: 0,
      selectedItemColor: utama,
      unselectedItemColor: teks.withValues(alpha: 0.5),
    ),
  );
}