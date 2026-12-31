import 'package:material_ui/material_ui.dart';

import '../providers/senior_hub_controller.dart';
import '../screens/documents_screen.dart';
import '../screens/eligibility_screen.dart';
import '../screens/favourites_screen.dart';
import '../screens/schemes_screen.dart';
import '../screens/settings_screen.dart';

abstract final class AppRoutes {
  // Named route paths for all SeniorHub destinations.
  static const String home = '/';
  static const String schemes = '/schemes';
  static const String eligibility = '/eligibility';
  static const String documents = '/documents';
  static const String favourites = '/favourites';
  static const String settings = '/settings';

  // Tab indexes inside the main IndexedStack shell (5 tabs follow Material 3 max).
  static const int homeTab = 0;
  static const int schemesTab = 1;
  static const int eligibilityTab = 2;
  static const int documentsTab = 3;
  static const int favouritesTab = 4;

  static const List<String> tabRoutes = [
    home,
    schemes,
    eligibility,
    documents,
    favourites,
  ];

  static const List<NavigationDestination> destinations = [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: 'Home',
    ),
    NavigationDestination(
      icon: Icon(Icons.account_balance_outlined),
      selectedIcon: Icon(Icons.account_balance),
      label: 'Schemes',
    ),
    NavigationDestination(
      icon: Icon(Icons.fact_check_outlined),
      selectedIcon: Icon(Icons.fact_check),
      label: 'Eligibility',
    ),
    NavigationDestination(
      icon: Icon(Icons.folder_outlined),
      selectedIcon: Icon(Icons.folder),
      label: 'Documents',
    ),
    NavigationDestination(
      icon: Icon(Icons.favorite_outline),
      selectedIcon: Icon(Icons.favorite),
      label: 'Favourites',
    ),
  ];

  static int? tabIndexForRoute(String routeName) {
    final index = tabRoutes.indexOf(routeName);
    return index >= 0 ? index : null;
  }

  static Future<T?> push<T>(BuildContext context, Widget page) {
    return Navigator.of(context).push<T>(
      MaterialPageRoute<T>(builder: (_) => page),
    );
  }

  static Future<T?> openSettings<T>(BuildContext context) {
    return Navigator.of(context).pushNamed<T>(settings);
  }

  static Route<dynamic>? onGenerateRoute(
    RouteSettings routeSettings, {
    required SeniorHubController controller,
    required ValueChanged<int> onOpenTab,
  }) {
    switch (routeSettings.name) {
      case schemes:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => SchemesScreen(
            controller: controller,
            onOpenTab: onOpenTab,
            showBackButton: true,
          ),
        );
      case eligibility:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => EligibilityScreen(
            onOpenTab: onOpenTab,
            showBackButton: true,
          ),
        );
      case documents:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const DocumentsScreen(showBackButton: true),
        );
      case favourites:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => FavouritesScreen(
            controller: controller,
            onOpenTab: onOpenTab,
            showBackButton: true,
          ),
        );
      case settings:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => SettingsScreen(controller: controller),
        );
      default:
        return null;
    }
  }
}
