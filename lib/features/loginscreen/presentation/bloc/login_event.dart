// import 'package:equatable/equatable.dart';
//
// abstract class LoginEvent extends Equatable {
//   @override
//   List<Object?> get props => [];
// }
//
// class LoginButtonPressed extends LoginEvent {
//   final String emailId;
//   final String password;
//
//   LoginButtonPressed({required this.emailId, required this.password});
//
//   @override
//   List<Object?> get props => [emailId, password];
// }



abstract class LoginEvent {}

class LoginButtonPressed extends LoginEvent {
  final String emailId;
  final String password;

  LoginButtonPressed({
    required this.emailId,
    required this.password,
  });
}

class CheckLoginStatus extends LoginEvent {}

class LogoutRequested extends LoginEvent {}