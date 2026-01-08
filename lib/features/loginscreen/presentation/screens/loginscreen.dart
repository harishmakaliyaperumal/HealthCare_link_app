// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:healthcare_app/features/loginscreen/presentation/bloc/login_event.dart';
// import 'package:healthcare_app/features/loginscreen/presentation/bloc/login_state.dart';
// import '../bloc/login_bloc.dart';
//
//
// class LoginScreen extends StatelessWidget {
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Login")),
//       body: BlocListener<LoginBloc, LoginState>(
//         listener: (context, state) {
//           if (state is LoginLoading) {
//             showDialog(
//               context: context,
//               builder: (_) => Center(child: CircularProgressIndicator()),
//               barrierDismissible: false,
//             );
//           } else if (state is LoginSuccess) {
//             Navigator.pop(context); // Remove loading
//             Navigator.pushReplacementNamed(context, '/home');
//           } else if (state is LoginFailure) {
//             Navigator.pop(context); // Remove loading
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(content: Text(state.error)),
//             );
//           }
//         },
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Center(
//             child: Column(
//               children: [
//                 TextField(
//                   controller: emailController,
//                   decoration: InputDecoration(labelText: "Email"),
//                 ),
//                 TextField(
//                   controller: passwordController,
//                   decoration: InputDecoration(labelText: "Password"),
//                   obscureText: true,
//                 ),
//                 SizedBox(height: 20),
//                 ElevatedButton(
//                   onPressed: () {
//                     BlocProvider.of<LoginBloc>(context).add(
//                       LoginButtonPressed(
//                         emailId: emailController.text,
//                         password: passwordController.text,
//                       ),
//                     );
//                   },
//                   child: Text("Login"),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:healthcare_app/features/home/presentation/home.dart';
import 'package:healthcare_app/features/loginscreen/presentation/bloc/login_event.dart';
import 'package:healthcare_app/features/loginscreen/presentation/bloc/login_state.dart';
import '../../../welcome/presentation/bloc/welcome_bloc.dart';
import '../../../welcome/presentation/bloc/welcome_event.dart';
import '../../../welcome/presentation/screens/welcome_screen.dart';
import '../../../welcome/presentation/widgets/welcome_widgets.dart';
import '../bloc/login_bloc.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loginBloc = BlocProvider.of<LoginBloc>(context);

    return Scaffold(
      body: BlocListener<LoginBloc, LoginState>(
        listener: (context, state) {
          if (state is LoginSuccess) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider(
                  create: (_) => WelcomeBloc()..add(InitWelcomeEvent()),
                  child: const WelcomeScreen(),
                ),
              ),
            );
          } else if (state is LoginFailure) {
            _showErrorSnackBar(state.error);
          }
          // Remove LoginLoading from listener - no dialog needed
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 150,
                      height: 150,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 150,
                          height: 150,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.local_hospital,
                            size: 80,
                            color: Colors.grey[600],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 40),

                  Text(
                    "Healthcare Login",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 30),

                  BlocBuilder<LoginBloc, LoginState>(
                    builder: (context, state) {
                      return TextField(
                        controller: emailController,
                        enabled: state is! LoginLoading, // Disable during loading
                        decoration: InputDecoration(
                          labelText: "Email",
                          prefixIcon: Icon(Icons.email),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.red),
                          ),
                          // Show loading state in text field
                          // suffixIcon: state is LoginLoading
                          //     ? Padding(
                          //   padding: const EdgeInsets.all(12.0),
                          //   child: SizedBox(
                          //     width: 16,
                          //     height: 16,
                          //     child: CircularProgressIndicator(
                          //       strokeWidth: 2,
                          //       color: Color(0xff02576D),
                          //     ),
                          //   ),
                          // )
                          //     : null,
                        ),
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  BlocBuilder<LoginBloc, LoginState>(
                    builder: (context, state) {
                      return TextField(
                        controller: passwordController,
                        enabled: state is! LoginLoading, // Disable during loading
                        decoration: InputDecoration(
                          labelText: "Password",
                          prefixIcon: Icon(Icons.lock),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.red),
                          ),
                        ),
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => state is! LoginLoading ? _handleLogin(loginBloc) : null,
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  BlocBuilder<LoginBloc, LoginState>(
                    builder: (context, state) {
                      return ElevatedButton(
                        onPressed: state is LoginLoading ? null : () => _handleLogin(loginBloc),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xff02576D),
                          disabledBackgroundColor: Colors.grey,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: state is LoginLoading
                            ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              "Logging in...",
                              style: TextStyle(fontSize: 16, color: Colors.white),
                            ),
                          ],
                        )
                            : Text(
                          "Login",
                          style: TextStyle(fontSize: 20, color: Colors.white),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  BlocBuilder<LoginBloc, LoginState>(
                    builder: (context, state) {
                      return TextButton(
                        onPressed: state is LoginLoading ? null : () {
                          // Implement forgot password functionality
                        },
                        child: Text(
                          "Forgot Password?",
                          style: TextStyle(
                            color: state is LoginLoading ? Colors.grey : null,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleLogin(LoginBloc loginBloc) {
    if (emailController.text.trim().isEmpty || passwordController.text.trim().isEmpty) {
      _showErrorSnackBar("Please enter email and password");
      return;
    }

    loginBloc.add(
      LoginButtonPressed(
        emailId: emailController.text.trim(),
        password: passwordController.text.trim(),
      ),
    );
  }
}
