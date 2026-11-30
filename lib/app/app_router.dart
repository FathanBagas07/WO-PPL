
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:worganice/features/admin/events/pages/admin_client_event_overview_page.dart';
import 'package:worganice/features/admin/pages/admin_home_page.dart';

import '../data/datasources/firebase_client_data_source.dart';
import '../data/datasources/firebase_event_datasource.dart';
import '../data/datasources/firebase_package_datasource.dart';

import '../data/repositories/firebase_client_repository.dart';
import '../data/repositories/firebase_event_repository.dart';
import '../data/repositories/firebase_package_repository.dart';

import '../domain/repositories/client_repository.dart';
import '../domain/repositories/event_repository.dart';
import '../domain/repositories/package_repository.dart';

import '../features/admin/clients/pages/client_form_page.dart';
import '../features/admin/clients/pages/client_list_page.dart';
import '../features/admin/clients/providers/client_provider.dart';

import '../features/admin/events/pages/admin_wedding_event_detail_page.dart';
import '../features/admin/events/pages/admin_wedding_event_list_page.dart';
import '../features/admin/events/providers/event_provider.dart';

import '../features/admin/packages/pages/admin_package_detail_page.dart';
import '../features/admin/packages/pages/admin_wedding_packages_page.dart';
import '../features/admin/packages/providers/package_provider.dart';

import '../features/auth/pages/login_page.dart';
import '../features/auth/pages/splash_page.dart';
import '../features/auth/providers/auth_provider.dart';

import '../features/client/pages/client_home_page.dart';

class AppRouter {
  AppRouter({
    required this._authProvider,
  }) {
    router = GoRouter(
      initialLocation: '/',
      refreshListenable: _authProvider,
      redirect: _handleRedirect,
      routes: [
        GoRoute(
          path: '/',
          name: 'splash',
          builder: (context, state) {
            return const SplashPage();
          },
        ),

        GoRoute(
          path: '/login',
          name: 'login',
          builder: (context, state) {
            return const LoginPage();
          },
        ),

        GoRoute(
          path: '/admin',
          name: 'admin-home',
          builder: (context, state) {
            return _buildEventProviders(
              child: AdminHomePage(
                currentNavIndex: 0,
                onNavTap: (index) {
                  _handleAdminNavigation(context, index);
                },
              ),
            );
          },
          routes: [
            // =========================
            // CLIENT MANAGEMENT
            // =========================
            GoRoute(
              path: 'clients',
              name: 'admin-clients',
              builder: (context, state) {
                return _buildClientProvider(
                  child: const ClientListPage(),
                );
              },
              routes: [
                GoRoute(
                  path: 'new',
                  name: 'admin-client-new',
                  builder: (context, state) {
                    return _buildClientProvider(
                      child: const ClientFormPage(),
                    );
                  },
                ),
                GoRoute(
                  path: ':clientId/edit',
                  name: 'admin-client-edit',
                  builder: (context, state) {
                    final clientId = state.pathParameters['clientId'];

                    if (clientId == null || clientId.isEmpty) {
                      return const Scaffold(
                        body: Center(
                          child: Text('ID klien tidak valid.'),
                        ),
                      );
                    }

                    return _buildClientProvider(
                      child: ClientFormPage(
                        clientId: clientId,
                      ),
                    );
                  },
                ),
              ],
            ),

            // =========================
            // PACKAGE MANAGEMENT
            // =========================
            GoRoute(
              path: 'packages',
              name: 'admin-packages',
              builder: (context, state) {
                return _buildPackageProvider(
                  child: AdminWeddingPackagesPage(
                    currentNavIndex: 2,
                    onNavTap: (index) {
                      _handleAdminNavigation(context, index);
                    },
                  ),
                );
              },
              routes: [
                GoRoute(
                  path: 'new',
                  name: 'admin-package-new',
                  builder: (context, state) {
                    return _buildPackageProvider(
                      child: AdminPackageDetailPage(
                        currentNavIndex: 2,
                        onNavTap: (index) {
                          _handleAdminNavigation(context, index);
                        },
                      ),
                    );
                  },
                ),
                GoRoute(
                  path: ':packageId/edit',
                  name: 'admin-package-edit',
                  builder: (context, state) {
                    final packageId =
                        state.pathParameters['packageId'];

                    if (packageId == null || packageId.isEmpty) {
                      return const Scaffold(
                        body: Center(
                          child: Text('ID paket tidak valid.'),
                        ),
                      );
                    }

                    return _buildPackageProvider(
                      child: AdminPackageDetailPage(
                        packageId: packageId,
                        currentNavIndex: 2,
                        onNavTap: (index) {
                          _handleAdminNavigation(context, index);
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),

        // =========================
        // EVENT MANAGEMENT
        // =========================
        GoRoute(
          path: '/admin/events',
          name: 'admin-events',
          builder: (context, state) {
            return _buildEventProviders(
              child: AdminWeddingEventListPage(
                currentNavIndex: 4,
                onNavTap: (index) {
                  _handleAdminNavigation(context, index);
                },
              ),
            );
          },
          routes: [
            GoRoute(
              path: 'new',
              name: 'admin-event-new',
              builder: (context, state) {
                return _buildEventProviders(
                  child: const AdminWeddingEventDetailPage(),
                );
              },
            ),
            GoRoute(
              path: ':eventId',
              name: 'admin-event-overview',
              builder: (context, state) {
                final eventId = state.pathParameters['eventId'];

                if (eventId == null || eventId.isEmpty) {
                  return const Scaffold(
                    body: Center(
                      child: Text('ID acara tidak valid.'),
                    ),
                  );
                }

                return _buildEventProviders(
                  child: AdminClientEventOverviewPage(
                    eventId: eventId,
                    currentNavIndex: 4,
                    onNavTap: (index) {
                      _handleAdminNavigation(context, index);
                    },
                  ),
                );
              },
            ),
            GoRoute(
              path: ':eventId/edit',
              name: 'admin-event-edit',
              builder: (context, state) {
                final eventId = state.pathParameters['eventId'];

                if (eventId == null || eventId.isEmpty) {
                  return const Scaffold(
                    body: Center(
                      child: Text('ID acara tidak valid.'),
                    ),
                  );
                }

                return _buildEventProviders(
                  child: AdminWeddingEventDetailPage(
                    eventId: eventId,
                  ),
                );
              },
            ),
          ],
        ),

        // =========================
        // CLIENT HOME
        // =========================
        GoRoute(
          path: '/client',
          name: 'client-home',
          builder: (context, state) {
            return const ClientHomePage();
          },
        ),
      ],
    );
  }

  final AuthProvider _authProvider;

  late final GoRouter router;

  // =========================
  // AUTH REDIRECT
  // =========================

  String? _handleRedirect(
    BuildContext context,
    GoRouterState state,
  ) {
    final authStatus = _authProvider.status;
    final currentLocation = state.matchedLocation;

    final isSplash = currentLocation == '/';
    final isLogin = currentLocation == '/login';

    if (authStatus == AuthStatus.initializing) {
      return isSplash ? null : '/';
    }

    if (authStatus == AuthStatus.error) {
      return isSplash ? null : '/';
    }

    if (authStatus == AuthStatus.unauthenticated) {
      return isLogin ? null : '/login';
    }

    if (authStatus == AuthStatus.authenticated) {
      if (isSplash || isLogin) {
        if (_authProvider.isAdmin) {
          return '/admin';
        }

        if (_authProvider.isClient) {
          return '/client';
        }

        return '/login';
      }

      if (currentLocation.startsWith('/admin') &&
          !_authProvider.isAdmin) {
        return '/client';
      }

      if (currentLocation.startsWith('/client') &&
          !_authProvider.isClient) {
        return '/admin';
      }
    }

    return null;
  }

  // =========================
  // ADMIN NAVIGATION
  // =========================

  void _handleAdminNavigation(
    BuildContext context,
    int index,
  ) {
    switch (index) {
      case 0:
        context.go('/admin');
        break;

      case 1:
        context.go('/admin/clients');
        break;

      case 2:
        context.go('/admin/packages');
        break;

      case 4:
        context.go('/admin/events');
        break;
    }
  }

  // =========================
  // PROVIDER BUILDERS
  // =========================

  Widget _buildClientProvider({
    required Widget child,
  }) {
    return ChangeNotifierProvider<ClientProvider>(
      create: (_) => _createClientProvider(),
      child: child,
    );
  }

  Widget _buildEventProviders({
    required Widget child,
  }) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<EventProvider>(
          create: (_) => _createEventProvider(),
        ),
        ChangeNotifierProvider<ClientProvider>(
          create: (_) => _createClientProvider(),
        ),
      ],
      child: child,
    );
  }

  Widget _buildPackageProvider({
    required Widget child,
  }) {
    return ChangeNotifierProvider<PackageProvider>(
      create: (_) => _createPackageProvider()..loadPackages(),
      child: child,
    );
  }

  // =========================
  // PROVIDER FACTORIES
  // =========================

  ClientProvider _createClientProvider() {
    final ClientRepository repository = FirebaseClientRepository(
      dataSource: FirebaseClientDataSource(),
    );

    return ClientProvider(
      repository: repository,
    );
  }

  EventProvider _createEventProvider() {
    final EventRepository repository = FirebaseEventRepository(
      dataSource: FirebaseEventDataSource(),
    );

    return EventProvider(
      repository: repository,
    );
  }

  PackageProvider _createPackageProvider() {
    final PackageRepository repository = FirebasePackageRepository(
      dataSource: FirebasePackageDataSource(),
    );

    return PackageProvider(
      repository: repository,
    );
  }

  void dispose() {
    router.dispose();
  }
}
