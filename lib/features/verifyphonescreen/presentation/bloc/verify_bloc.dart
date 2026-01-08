import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:healthcare_app/features/verifyphonescreen/presentation/bloc/verify_event.dart';
import 'package:healthcare_app/features/verifyphonescreen/presentation/bloc/verify_state.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';

import '../../data/repository/phone_repository_impl.dart';

class PhoneFormBloc extends Bloc<PhoneFormEvent, PhoneFormState> {
  final PhoneFormRepository repository;

  PhoneFormBloc(this.repository) : super(PhoneFormInitial()) {
    on<PhoneNumberChanged>((event, emit) {
      // Could be used to update local state for form validation
    });

    on<VerifyPhoneNumber>((event, emit) async {
      emit(PhoneFormLoading());

      try {
        final prefs = await SharedPreferences.getInstance();
        final jwt = prefs.getString('jwt');
        final hospitalId = prefs.getInt('hospital_id');

        if (jwt == null || hospitalId == null) {
          emit(PhoneFormFailure("Authentication error. Try again later."));
          return;
        }

        final statusCode = await repository.verifyPhoneNumber(
          phoneNumber: event.phoneNumber,
          jwt: jwt,
          hospitalId: hospitalId,
        );

        emit(PhoneFormSuccess(statusCode));
      } catch (e) {
        emit(PhoneFormFailure("Verification failed: ${e.toString()}"));
      }
    });


    on<PhoneFormReloadedEvent>((event, emit) async {
      emit(PhoneFormInitial()); // optional loading state
      await Future.delayed(Duration(milliseconds: 100)); // simulate data refresh
      emit(PhoneFormLoading());
    });


  }
}

