abstract class PhoneFormState {}

class PhoneFormInitial extends PhoneFormState {}

class PhoneFormLoading extends PhoneFormState {}

class PhoneFormSuccess extends PhoneFormState {
  final int statusCode;
  PhoneFormSuccess(this.statusCode);
}

class PhoneFormFailure extends PhoneFormState {
  final String message;
  PhoneFormFailure(this.message);
}
