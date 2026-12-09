import 'package:fillmydish_mobile/screens/logs_page.dart';
import 'package:fillmydish_mobile/services/auth_state.dart';
import 'package:fillmydish_mobile/widgets/auth_guard.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../screens/home_page.dart';
import '../screens/saved_recipe_page.dart';
import '../screens/meal_plan_page.dart';
import '../screens/review_page.dart';
import '../screens/profile_page.dart';
import '../screens/recipe_finder_page.dart';
import '../theme/app_colors.dart';

class AppScaffold extends StatefulWidget {
  const AppScaffold({super.key});

  @override
  State<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends State<AppScaffold> {
  final List<String> _pages = [
    'Home',
    'Find Recipe',
    'Saved Recipe',
    'Meal Plan',
    'Review',
    'Profile',
    'Logs',
  ];

  int _selectedIndex = 0;
  static const _protectedPages = {1, 2, 3, 5, 6};

  Future<void> _openPage(int index) async {
    if (_protectedPages.contains(index)) {
      final ok = await ensureLoggedIn(context);
      if (!ok || !mounted) return;
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _selectedIndex == 2
          ? null
          : AppBar(
              backgroundColor: AppColors.primary2,
              foregroundColor: Colors.white,
              elevation: 0,
              centerTitle: false,
              automaticallyImplyLeading: false,

              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'FillMyDish',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                  Text(
                    _pages[_selectedIndex],
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              toolbarHeight: 80,
            ),

      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            color: _selectedIndex == 3 ? Colors.white : null,
            image: const DecorationImage(
              image: AssetImage('assets/images/bg.png'),
              scale: 4.0,
              fit: BoxFit.none,
              repeat: ImageRepeat.repeat,
              alignment: Alignment.topLeft,
            ),
          ),
          child: _selectedIndex == 0
              ? HomePage(onFindRecipe: () => _openPage(1))
              : _selectedIndex == 1
              ? InputPage(onViewSaved: () => _openPage(2))
              : _selectedIndex == 2
              ? const SavedRecipePage()
              : _selectedIndex == 3
              ? const MealPlanPage()
              : _selectedIndex == 4
              ? const ReviewPage()
              : _selectedIndex == 5
              ? const ProfilePage()
              : _selectedIndex == 6
              ? const LogsPage()
              : Center(child: Text('Halaman ${_pages[_selectedIndex]}')),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.primary1,

        selectedItemColor: const Color(0xFFFFD777),
        unselectedItemColor: Colors.white70,

        selectedFontSize: 11,
        unselectedFontSize: 10,

        currentIndex: _selectedIndex,
        onTap: _openPage,

        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Find'),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_outline),
            label: 'Saved',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            label: 'Plan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.rate_review_outlined),
            label: 'Review',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
          if (context.read<AuthState>().isModerator)
            BottomNavigationBarItem(icon: Icon(Icons.article), label: 'Logs'),
        ],
      ),
    );
  }
}
