import 'package:material_ui/material_ui.dart';

import '../core/app_strings.dart';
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

  static List<NavigationDestination> destinations(AppStrings s) => [
        NavigationDestination(
          icon: const Icon(Icons.home_outlined),
          selectedIcon: const Icon(Icons.home),
          label: s.navHome,
        ),
        NavigationDestination(
          icon: const Icon(Icons.account_balance_outlined),
          selectedIcon: const Icon(Icons.account_balance),
          label: s.navSchemes,
        ),
        NavigationDestination(
          icon: const Icon(Icons.fact_check_outlined),
          selectedIcon: const Icon(Icons.fact_check),
          label: s.navEligibility,
        ),
        NavigationDestination(
          icon: const Icon(Icons.folder_outlined),
          selectedIcon: const Icon(Icons.folder),
          label: s.navDocuments,
        ),
        NavigationDestination(
          icon: const Icon(Icons.favorite_outline),
          selectedIcon: const Icon(Icons.favorite),
          label: s.navFavourites,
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
            controller: controller,
            onOpenTab: onOpenTab,
            showBackButton: true,
          ),
        );
      case documents:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => DocumentsScreen(
            controller: controller,
            onOpenTab: onOpenTab,
            showBackButton: true,
          ),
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
