import 'package:flutter/material.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/admin_screen.dart';

class AppMenu extends StatelessWidget implements PreferredSizeWidget {
  const AppMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Pantalla grande → botones en línea
        if (constraints.maxWidth >= 1000) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _menuButton(context, "Inicio", const HomeScreen()),
              _menuButton(context, "Admin", const AdminScreen()),
              _menuButton(context, "Login", const LoginScreen()),
              _menuButton(context, "Registro", const RegisterScreen()),
            ],
          );
        }

        // Pantalla pequeña → popup
        return PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'catalogo':
                Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const HomeScreen()));
                break;
              case 'admin':
                Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AdminScreen()));
                break;
              case 'login':
                Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()));
                break;
              case 'register':
                Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const RegisterScreen()));
                break;
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'catalogo', child: Text("Catálogo")),
            PopupMenuItem(value: 'admin', child: Text("Admin")),
            PopupMenuItem(value: 'login', child: Text("Login")),
            PopupMenuItem(value: 'register', child: Text("Registro")),
          ],
        );
      },
    );
  }

  Widget _menuButton(BuildContext context, String label, Widget screen) {
    return TextButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => screen),
        );
      },
      child: Text(
        label,
        style: const TextStyle(
          color: Color.fromARGB(255, 149, 91, 3),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
