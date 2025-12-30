import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/user_service.dart';
import '../viewmodels/auth_viewmodel.dart';

import 'course_list_page.dart';
import 'my_progress_page.dart';
import 'profile_page.dart';
import 'admin_students_progress_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final userService = UserService();
    final auth = Provider.of<AuthViewModel>(context, listen: false);

    return StreamBuilder<String?>(
      stream: userService.roleStream(),
      builder: (context, snapshot) {
        final role = snapshot.data ?? 'student';

        // 📌 Pages selon rôle
        final pages = role == 'admin'
            ? const [
                CourseListPage(),
                AdminStudentsProgressPage(),
                ProfilePage(),
              ]
            : const [
                CourseListPage(),
                MyProgressPage(),
                ProfilePage(),
              ];

        return Scaffold(
          body: IndexedStack(
            index: _currentIndex,
            children: pages,
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() => _currentIndex = index);
            },
            selectedItemColor: Colors.indigo,
            items: role == 'admin'
                ? const [
                    BottomNavigationBarItem(
                      icon: Icon(Icons.menu_book),
                      label: "Cours",
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.admin_panel_settings),
                      label: "Étudiants",
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.person),
                      label: "Profil",
                    ),
                  ]
                : const [
                    BottomNavigationBarItem(
                      icon: Icon(Icons.menu_book),
                      label: "Cours",
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.insights),
                      label: "Progression",
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.person),
                      label: "Profil",
                    ),
                  ],
          ),
        );
      },
    );
  }
}
