import 'package:material_ui/material_ui.dart';

import '../utils/app_tabs.dart';
import '../widgets/app_bottom_bar.dart';
import 'favorites/favorites_screen.dart';
import 'home/home_screen.dart';
import 'nearby/nearby_screen.dart';
import 'search/search_screen.dart';
import 'tickets/tickets_screen.dart';

/// The main page of the app: shows one tab screen + the bottom bar.
/// The open tab is kept in AppTabs.current, so any screen can change it.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuilds every time AppTabs.current changes
    return ValueListenableBuilder<int>(
      valueListenable: AppTabs.current,
      builder: (context, currentTab, child) {
        return Scaffold(
          // IndexedStack keeps each tab alive, so it doesn't reload when we
          // switch. Same order as the bottom bar items.
          body: IndexedStack(
            index: currentTab,
            children: const [
              HomeScreen(),
              SearchScreen(),
              NearbyScreen(),
              FavoritesScreen(),
              TicketsScreen(),
            ],
          ),
          bottomNavigationBar: AppBottomBar(
            currentIndex: currentTab,
            onTap: AppTabs.open,
          ),
        );
      },
    );
  }
}
