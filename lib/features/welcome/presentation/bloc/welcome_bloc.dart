import 'package:flutter_bloc/flutter_bloc.dart';
import 'welcome_event.dart';
import 'welcome_state.dart';

class WelcomeBloc extends Bloc<WelcomeEvent, WelcomeState> {
  WelcomeBloc() : super(WelcomeInitial()) {

    on<InitWelcomeEvent>((event, emit) {
      emit(WelcomeLoaded());
    });


    on<WelcomeReloadedEvent>((event, emit) async {
      emit(WelcomeInitial()); // optional loading state
      await Future.delayed(Duration(milliseconds: 100)); // simulate data refresh
      emit(WelcomeLoaded());
    });

  }
}
