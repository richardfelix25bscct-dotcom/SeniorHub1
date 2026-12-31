import 'package:material_ui/material_ui.dart';

import 'core/app_constants.dart';
import 'providers/senior_hub_controller.dart';
import 'routes/app_routes.dart';
import 'screens/dashboard_screen.dart';
import 'screens/documents_screen.dart';
import 'screens/eligibility_screen.dart';
import 'screens/favourites_screen.dart';
import 'screens/schemes_screen.dart';
import 'theme/app_theme.dart';

class SeniorHubApp extends StatefulWidget {
  const SeniorHubApp({
    super.key,
    required this.controller,
    this.initialRoute = AppRoutes.home,
  });

  final SeniorHubController controller;
  final String initialRoute;

  @override
  State<SeniorHubApp> createState() => _SeniorHubAppState();
}

class _SeniorHubAppState extends State<SeniorHubApp> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = AppRoutes.tabIndexForRoute(widget.initialRoute) ?? AppRoutes.homeTab;
  }

  void _openTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final s = controller.strings;
        final destinations = <Widget>[
          DashboardScreen(controller: controller, onOpenTab: _openTab),
          SchemesScreen(controller: controller, onOpenTab: _openTab),
          EligibilityScreen(controller: controller, onOpenTab: _openTab),
          DocumentsScreen(controller: controller, onOpenTab: _openTab),
          FavouritesScreen(controller: controller, onOpenTab: _openTab),
        ];

        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: controller.highContrast ? AppTheme.lightHighContrast : AppTheme.light,
          darkTheme: controller.highContrast ? AppTheme.darkHighContrast : AppTheme.dark,
          themeMode: controller.themeMode,
          onGenerateRoute: (routeSettings) => AppRoutes.onGenerateRoute(
            routeSettings,
            controller: controller,
            onOpenTab: _openTab,
          ),
          builder: (context, child) {
            final mediaQuery = MediaQuery.of(context);
            final combinedScaler = TextScaler.linear(
              mediaQuery.textScaler.scale(1.0) * controller.textScale,
            );
            return MediaQuery(
              data: mediaQuery.copyWith(textScaler: combinedScaler),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: Scaffold(
            body: IndexedStack(index: _selectedIndex, children: destinations),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _openTab,
              destinations: AppRoutes.destinations(s),
            ),
          ),
        );
      },
    );
  }
}
