import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:healthcare_app/features/home/presentation/home.dart';
import 'package:healthcare_app/features/loginscreen/presentation/bloc/login_bloc.dart';
import 'package:healthcare_app/features/loginscreen/presentation/screens/loginscreen.dart';

import '../../loginscreen/domain/repositories/login_repository.dart';
// import 'package:healthcare_app/features/loginscreen/data/repositories/login_repository.dart';

class AppBarWithMenu extends StatelessWidget implements PreferredSizeWidget {
  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      leading: PopupMenuButton<String>(
        icon: Icon(Icons.menu, color: Colors.black), // Hamburger icon
        onSelected: (value) {
          if (value == 'logout') {
            // Handle logout here
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => BlocProvider(
                  create: (context) => LoginBloc(
                    loginRepository: LoginRepository(),
                  ),
                  child: LoginScreen(),
                ),
              ),
            );
          }
        },
        itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
          const PopupMenuItem<String>(
            value: 'logout',
            child: Text('Logout'),
          ),
        ],
      ),
      title: const Text(
        "Medical Appointment",
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: Colors.black,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.camera_alt, color: Colors.black),
          tooltip: "Scan documents",
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => HomeScreen()),
            );
          },
        ),
      ],
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}
