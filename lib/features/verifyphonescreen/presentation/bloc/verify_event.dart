abstract class PhoneFormEvent {}

class PhoneNumberChanged extends PhoneFormEvent {
  final String phoneNumber;
  PhoneNumberChanged(this.phoneNumber);
}

class VerifyPhoneNumber extends PhoneFormEvent {
  final String phoneNumber;
  VerifyPhoneNumber(this.phoneNumber);
}

class PhoneFormReloadedEvent extends PhoneFormEvent {}


