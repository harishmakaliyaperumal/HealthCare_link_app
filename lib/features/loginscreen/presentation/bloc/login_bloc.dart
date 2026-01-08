import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/login_repository.dart';
import 'login_event.dart';
import 'login_state.dart';


class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final LoginRepository loginRepository;

  LoginBloc({required this.loginRepository}) : super(LoginInitial()) {
    on<LoginButtonPressed>((event, emit) async {
      // Check if fields are empty
      if (event.emailId.trim().isEmpty || event.password.trim().isEmpty) {
        emit(LoginFailure("Please enter both email and password"));
        return;
      }

      // Email format validation using RegExp
      final emailRegex = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$");
      if (!emailRegex.hasMatch(event.emailId.trim())) {
        emit(LoginFailure("Invalid email format"));
        return;
      }

      emit(LoginLoading());

      try {
        final data = await loginRepository.login(event.emailId.trim(), event.password.trim());
        emit(LoginSuccess(response: data));
      } catch (e) {
        emit(LoginFailure(e.toString().replaceAll('Exception: ', '')));
      }
    });

  }
}





