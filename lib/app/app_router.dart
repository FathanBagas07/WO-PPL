import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/datasources/firebase_client_data_source.dart';
import '../data/repositories/firebase_client_repository.dart';
import '../features/admin/clients/pages/client_form_page.dart';
import '../features/admin/clients/pages/client_list_page.dart';
import '../features/admin/clients/providers/client_provider.dart';
import '../features/admin/pages/admin_home_page.dart';
import '../features/auth/pages/login_page.dart';
import '../features/auth/pages/splash_page.dart';
import '../features/auth/providers/auth_provider.dart';
import '../features/client/pages/client_home_page.dart';

class AppRouter {
  final AuthProvider authProvider;

  late final GoRouter router;

  AppRouter({required this.authProvider}) {
    router = GoRouter(
      initialLocation: '/',
      refreshListenable: authProvider,
      redirect: (context, state) {
        final location = state.matchedLocation;

        final isSplash = location == '/';
        final isLogin = location == '/login';
        final isAuthError = location == '/auth-error';

        // Sedang memeriksa sesi autentikasi.
        if (authProvider.isInitializing) {
          return isSplash ? null : '/';
        }

        // Terjadi kesalahan autentikasi.
        if (authProvider.hasError) {
          if (isLogin || isAuthError) {
            return null;
          }

          return '/auth-error';
        }

        // Pengguna belum login.
        if (authProvider.isUnauthenticated) {
          return isLogin ? null : '/login';
        }

        // Pengguna sudah login.
        if (authProvider.isAuthenticated) {
          // Arahkan pengguna dari halaman publik ke dashboard
          // berdasarkan role akun.
          if (isSplash || isLogin || isAuthError) {
            return authProvider.isAdmin ? '/admin' : '/client';
          }

          // Admin tidak boleh memasuki halaman Klien.
          if (location.startsWith('/client') && authProvider.isAdmin) {
            return '/admin';
          }

          // Klien tidak boleh memasuki seluruh halaman Admin.
          if (location.startsWith('/admin') && authProvider.isClient) {
            return '/client';
          }
        }

        return null;
      },

      routes: [
        // =====================================================
        // AUTHENTICATION
        // =====================================================

        GoRoute(
          path: '/',
          name: 'splash',
          builder: (context, state) => const SplashPage(),
        ),

        GoRoute(
          path: '/login',
          name: 'login',
          builder: (context, state) {
            return LoginPage(
              onLoginSubmit: (email, password) async {
                await context.read<AuthProvider>().signIn(
                  email: email,
                  password: password,
                );
              },
            );
          },
        ),

        GoRoute(
          path: '/auth-error',
          name: 'auth-error',
          builder: (context, state) {
            return const AuthErrorPlaceholderPage();
          },
        ),

        // =====================================================
        // ADMIN
        // =====================================================
        GoRoute(
          path: '/admin',
          name: 'admin',
          builder: (context, state) {
            return AdminHomePage(
              onLogoutTap: () => _handleSignOut(context),
              onNavTap: (index) {
                switch (index) {
                  case 0:
                    context.go('/admin');
                    break;

                  case 1:
                    context.go('/admin/clients');
                    break;
                }
              },
            );
          },
        ),

        // MO3: Daftar Klien.
        GoRoute(
          path: '/admin/clients',
          name: 'admin-clients',
          builder: (context, state) {
            return ChangeNotifierProvider<ClientProvider>(
              create: (_) => ClientProvider(
                repository: FirebaseClientRepository(
                  dataSource: FirebaseClientDataSource(),
                ),
              ),
              child: const ClientListPage(),
            );
          },
        ),

        // MO4: Tambah Klien.
        GoRoute(
          path: '/admin/clients/new',
          name: 'admin-client-create',
          builder: (context, state) {
            return ChangeNotifierProvider<ClientProvider>(
              create: (_) => ClientProvider(
                repository: FirebaseClientRepository(
                  dataSource: FirebaseClientDataSource(),
                ),
              ),
              child: const ClientFormPage(),
            );
          },
        ),

        // MO4: Ubah Profil Klien.
        GoRoute(
          path: '/admin/clients/:clientId/edit',
          name: 'admin-client-edit',
          builder: (context, state) {
            return ChangeNotifierProvider<ClientProvider>(
              create: (_) => ClientProvider(
                repository: FirebaseClientRepository(
                  dataSource: FirebaseClientDataSource(),
                ),
              ),
              child: ClientFormPage(clientId: state.pathParameters['clientId']),
            );
          },
        ),

        // =====================================================
        // CLIENT
        // =====================================================
        GoRoute(
          path: '/client',
          name: 'client',
          builder: (context, state) {
            return ClientHomePage(onLogoutTap: () => _handleSignOut(context));
          },
        ),
      ],
    );
  }

  void dispose() {
    router.dispose();
  }
}

// ===========================================================
// AUTH ERROR PAGE
// ===========================================================

class AuthErrorPlaceholderPage extends StatelessWidget {
  const AuthErrorPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 56),

              const SizedBox(height: 16),

              const Text(
                'Autentikasi Bermasalah',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 8),

              Text(
                authProvider.errorMessage ??
                    'Terjadi kesalahan saat memeriksa akun.',
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: () async {
                  await context.read<AuthProvider>().returnToLogin();

                  if (!context.mounted) return;

                  context.go('/login');
                },
                child: const Text('Kembali ke Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===========================================================
// SIGN OUT
// ===========================================================

Future<void> _handleSignOut(BuildContext context) async {
  try {
    await context.read<AuthProvider>().signOut();
  } catch (_) {
    // Perubahan status autentikasi dan redirect
    // ditangani oleh AuthProvider dan GoRouter.
  }
}
