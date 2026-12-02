import 'package:go_router/go_router.dart';

import 'screens/alat_screen.dart';
import 'screens/beranda_screen.dart';
import 'screens/jadwal_screen.dart';
import 'screens/laporan_screen.dart';
import 'screens/pesanan_detail_screen.dart';
import 'screens/pesanan_form_screen.dart';
import 'screens/pesanan_screen.dart';
import 'screens/petani_detail_screen.dart';
import 'screens/petani_screen.dart';
import 'widgets/main_shell.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) =>
          MainShell(location: state.uri.path, child: child),
      routes: [
        GoRoute(path: '/', builder: (context, state) => const BerandaScreen()),
        GoRoute(
          path: '/pesanan',
          builder: (context, state) => const PesananScreen(),
        ),
        GoRoute(
          path: '/jadwal',
          builder: (context, state) => const JadwalScreen(),
        ),
        GoRoute(
          path: '/laporan',
          builder: (context, state) => const LaporanScreen(),
        ),
      ],
    ),
    GoRoute(path: '/alat', builder: (context, state) => const AlatScreen()),
    GoRoute(path: '/petani', builder: (context, state) => const PetaniScreen()),
    GoRoute(
      path: '/petani/:id',
      builder: (context, state) => PetaniDetailScreen(
        petaniId: int.parse(state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: '/pesanan/baru',
      builder: (context, state) => const PesananFormScreen(),
    ),
    GoRoute(
      path: '/pesanan/:id',
      builder: (context, state) => PesananDetailScreen(
        pesananId: int.parse(state.pathParameters['id']!),
      ),
    ),
  ],
);
