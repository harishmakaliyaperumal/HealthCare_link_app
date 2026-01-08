// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import '../bloc/login_bloc.dart';
// import '../bloc/login_event.dart';
// import '../bloc/login_state.dart';
//
// class LoginForm extends StatelessWidget {
//   const LoginForm({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocBuilder<LoginBloc, LoginState>(
//       builder: (context, state) {
//         return Column(
//           children: [
//             TextField(
//               decoration: const InputDecoration(labelText: 'Email'),
//               onChanged: (value) => context.read<LoginBloc>().add(LoginUsernameChanged(value)),
//             ),
//             const SizedBox(height: 16),
//             TextField(
//               obscureText: true,
//               decoration: const InputDecoration(labelText: 'Password'),
//               onChanged: (value) => context.read<LoginBloc>().add(LoginPasswordChanged(value)),
//             ),
//             const SizedBox(height: 24),
//             ElevatedButton(
//               onPressed: () =>
//                   context.read<LoginBloc>().add(LoginSubmitted()),
//               child: state is LoginLoading
//                   ? const CircularProgressIndicator()
//                   : const Text('Login'),
//             ),
//             if (state is LoginFailure)
//               const Padding(
//                 padding: EdgeInsets.only(top: 12),
//                 child: Text(
//                   "Login Failed",
//                   style: TextStyle(color: Colors.red),
//                 ),
//               ),
//           ],
//         );
//       },
//     );
//   }
// }
