
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../home/presentation/widgets/doctor.dart';
import '../../data/models/slot_models.dart';
import '../../domain/repo/registerimple.dart';
import 'form_event.dart';
import 'form_state.dart';

class FormFillBloc extends Bloc<FormFillEvent, FormFillState> {

  FormFillBloc() : super( FormFillState()) {
    on<InitializeFormEvent>(_onInitializeForm);
    on<LoadDoctorsEvent>(_onLoadDoctors);
    on<UpdateFormFieldEvent>(_onUpdateFormField);
    on<SelectDoctorEvent>(_onSelectDoctor);
    on<SelectDateEvent>(_onSelectDate);
    on<LoadDoctorSlotsEvent>(_onLoadDoctorSlots);
    on<SelectTimeSlotEvent>(_onSelectTimeSlot);
    on<UploadFilesEvent>(_onUploadFiles);
    on<RemoveFileEvent>(_onRemoveFile);
    on<SubmitFormEvent>(_onSubmitForm);
    on<ClearFieldErrorEvent>(_onClearFieldError);
  }

  void _onInitializeForm(InitializeFormEvent event, Emitter<FormFillState> emit) {
    Map<String, String> formFields = {};
    String? dobBackendFormat;


    if (event.formData != null) {
      formFields = {
        'fullName': event.formData?["full_name"] ?? '',
        'dob': event.formData?["date_of_birth"] ?? '',
        'phone': event.formData?["contact_number"] ?? '',
        'email': event.formData?["email_address"] ?? '',
        'address': event.formData?["residential_address"] ?? '',
        'emergencyContact': event.formData?["phone_number"] ?? '',
      };

      // Calculate age from DOB if available
      String ageText = '';


      if (formFields['dob']?.isNotEmpty == true) {
        try {
          DateTime dob;
          if (formFields['dob']!.contains('/')) {
            final parts = formFields['dob']!.split('/');
            if (parts.length == 3) {
              dob = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
            } else {
              throw FormatException('Invalid date format');
            }
          } else {
            dob = DateFormat('yyyy-MM-dd').parse(formFields['dob']!);
          }

          final now = DateTime.now();
          int age = now.year - dob.year;
          if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
            age--;
          }
          ageText = age.toString();
          dobBackendFormat = DateFormat('yyyy-MM-dd').format(dob);
        } catch (e) {
          print('Error calculating age: $e');
        }
      }

      formFields['age'] = ageText;
    }

    emit(state.copyWith(
      formFields: formFields,
      selectedGender: event.formData?["patientgender"],
      dobBackendFormat: dobBackendFormat,
    ));

    // Load doctors after initialization
    add(LoadDoctorsEvent());
  }

  Future<void> _onLoadDoctors(LoadDoctorsEvent event, Emitter<FormFillState> emit) async {
    emit(state.copyWith(isLoadingDoctors: true));

    try {
      final prefs = await SharedPreferences.getInstance();
      final jwt = prefs.getString('jwt');
      final hospitalId = prefs.getInt('hospital_id');

      if (jwt == null || hospitalId == null) {
        emit(state.copyWith(
          isLoadingDoctors: false,
          errorMessage: 'Authentication required',
        ));
        return;
      }

      final fetchedDoctors = await fetchDoctorsWithDio(hospitalId, jwt);
      emit(state.copyWith(
        doctors: fetchedDoctors,
        isLoadingDoctors: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoadingDoctors: false,
        errorMessage: 'Error fetching doctors: $e',
      ));
    }
  }

  void _onUpdateFormField(UpdateFormFieldEvent event, Emitter<FormFillState> emit) {
    final updatedFields = Map<String, String>.from(state.formFields);
    updatedFields[event.fieldName] = event.value;

    // Handle special cases
    Map<String, String> additionalUpdates = {};
    String? dobBackendFormat = state.dobBackendFormat;

    // Handle DOB and age calculation
    if (event.fieldName == 'dob' && event.value.isNotEmpty) {
      try {
        DateTime dob;
        if (event.value.contains('/')) {
          final parts = event.value.split('/');
          if (parts.length == 3) {
            dob = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
          } else {
            throw FormatException('Invalid date format');
          }
        } else {
          dob = DateFormat('yyyy-MM-dd').parse(event.value);
        }

        final now = DateTime.now();
        int age = now.year - dob.year;
        if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
          age--;
        }
        additionalUpdates['age'] = age.toString();
        dobBackendFormat = DateFormat('yyyy-MM-dd').format(dob);
      } catch (e) {
        print('Error calculating age: $e');
      }
    }

    // Clear field errors when user starts typing
    Map<String, bool> updatedErrors = Map<String, bool>.from(state.fieldErrors);
    if (event.value.isNotEmpty && updatedErrors[event.fieldName] == true) {
      updatedErrors[event.fieldName] = false;
    }

    emit(state.copyWith(
      formFields: {...updatedFields, ...additionalUpdates},
      fieldErrors: updatedErrors,
      dobBackendFormat: dobBackendFormat,
    ));
  }

  Future<void> _onSelectDoctor(SelectDoctorEvent event, Emitter<FormFillState> emit) async {
    emit(state.copyWith(
      selectedDoctor: event.doctor,
      clearSlotSelection: true,
      doctorSlotsResponse: null,
    ));

    // Load slots for the selected doctor
    add(LoadDoctorSlotsEvent());
  }

  void _onSelectDate(SelectDateEvent event, Emitter<FormFillState> emit) {
    emit(state.copyWith(
      selectedDate: event.date,
      clearSlotSelection: true,
      doctorSlotsResponse: null,
    ));

    // Load slots for the new date if doctor is selected
    if (state.selectedDoctor != null) {
      add(LoadDoctorSlotsEvent());
    }
  }

  Future<void> _onLoadDoctorSlots(LoadDoctorSlotsEvent event, Emitter<FormFillState> emit) async {
    if (state.selectedDoctor == null) {
      emit(state.copyWith(errorMessage: 'No doctor selected'));
      return;
    }

    emit(state.copyWith(
      isLoadingSlots: true,
      doctorSlotsResponse: null,
      clearSlotSelection: true,
    ));

    try {
      final prefs = await SharedPreferences.getInstance();
      final jwt = prefs.getString('jwt');

      if (jwt == null) {
        throw Exception('Authentication token not found');
      }

      final formattedDate = DateFormat('yyyy-MM-dd').format(state.selectedDate);
      final response = await fetchDoctorSlots(state.selectedDoctor!.id, formattedDate);

      emit(state.copyWith(
        doctorSlotsResponse: response,
        isLoadingSlots: false,
      ));

      // Check if slots are available
      final matchingSlots = _getMatchingDaySlots(response);
      if (matchingSlots.isEmpty) {
        emit(state.copyWith(
          successMessage: 'No slots available for Dr. ${state.selectedDoctor!.firstname} ${state.selectedDoctor!.lastName} on ${DateFormat('EEEE, MMM d').format(state.selectedDate)}. Please try another date.',
        ));
      } else {
        emit(state.copyWith(
          successMessage: '${_getTotalAvailableSlots(matchingSlots)} slots available for ${DateFormat('EEEE, MMM d').format(state.selectedDate)}',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        isLoadingSlots: false,
        doctorSlotsResponse: null,
        errorMessage: 'Failed to load doctor slots for ${DateFormat('MMM d').format(state.selectedDate)}. Please try again or select another date.',
      ));
    }
  }

  void _onSelectTimeSlot(SelectTimeSlotEvent event, Emitter<FormFillState> emit) {
    emit(state.copyWith(
      selectedDaySlotId: event.daySlotId,
      selectedSlotTimeId: event.slotTimeId,
      selectedSlotSplitTimeId: event.slotSplitTimeId,
      selectedStartTime: event.startTime,
      selectedEndTime: event.endTime,
      successMessage: 'Selected ${event.startTime} - ${event.endTime}',
    ));
  }

  void _onUploadFiles(UploadFilesEvent event, Emitter<FormFillState> emit) {
    final updatedFiles = List<PlatformFile>.from(state.uploadedFiles);
    updatedFiles.addAll(event.files);

    emit(state.copyWith(uploadedFiles: updatedFiles));
  }

  void _onRemoveFile(RemoveFileEvent event, Emitter<FormFillState> emit) {
    final updatedFiles = List<PlatformFile>.from(state.uploadedFiles);
    if (event.index < updatedFiles.length) {
      updatedFiles.removeAt(event.index);
    }

    emit(state.copyWith(uploadedFiles: updatedFiles));
  }

  Future<void> _onSubmitForm(SubmitFormEvent event, Emitter<FormFillState> emit) async {
    // Validate form
    final validationResult = _validateForm();
    if (!validationResult.isValid) {
      emit(state.copyWith(
        fieldErrors: validationResult.errors,
        status: FormStatus.validationError,
        errorMessage: validationResult.errorMessage,
      ));
      return;
    }

    emit(state.copyWith(isSubmitting: true, status: FormStatus.loading));

    try {
      // Prepare form data
      Map<String, dynamic> patientData = {
        'patientName': state.formFields['fullName']?.trim() ?? '',
        'dob': state.dobBackendFormat ?? '',
        'age': state.formFields['age']?.trim() ?? '',
        'gender': state.selectedGender,
        'mobileNumber': state.formFields['phone']?.trim() ?? '',
        'emailId': state.formFields['email']?.trim() ?? '',
        'address': state.formFields['address']?.trim() ?? '',
        'currentAddress': state.formFields['currentAddress']?.trim() ?? '',
        'emergencyContact': state.formFields['emergencyContact']?.trim() ?? '',
        'emergencyName': state.formFields['emergencyName']?.trim() ?? '',
        'relationshipType': state.selectedRelationshipType,
        'policyNumber': state.formFields['policyNumber']?.trim() ?? '',
        'disability': state.hasDisability.toString(),
        'hospitalId': await _getHospitalId(),
        'doctorId': state.selectedDoctor!.id,
        'appointmentDate': DateFormat('yyyy-MM-dd').format(state.selectedDate),
        'daySlotId': state.selectedDaySlotId.toString(),
        'timeSlotId': state.selectedSlotTimeId.toString(),
        'doctorSlotSplitTimeId': state.selectedSlotSplitTimeId.toString(),
        'slotStartTime': state.selectedStartTime,
        'slotEndTime': state.selectedEndTime,
        'slotTime': '15 mins',
        'patientNotes': state.formFields['patientNotes']?.trim() ?? '',
        'appointmentType': "ONLINE",
      };

      final result = await registerPatientAsForm(patientData);

      if (result['success']) {
        emit(state.copyWith(
          isSubmitting: false,
          status: FormStatus.success,
          successMessage: 'Appointment booked successfully!',
        ));
      } else {
        emit(state.copyWith(
          isSubmitting: false,
          status: FormStatus.error,
          errorMessage: result['message'] ?? 'Failed to book appointment',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        status: FormStatus.error,
        errorMessage: 'An error occurred while booking appointment: ${e.toString()}',
      ));
    }
  }

  void _onClearFieldError(ClearFieldErrorEvent event, Emitter<FormFillState> emit) {
    final updatedErrors = Map<String, bool>.from(state.fieldErrors);
    updatedErrors[event.fieldName] = false;

    emit(state.copyWith(fieldErrors: updatedErrors));
  }

  // Helper methods
  ValidationResult _validateForm() {
    Map<String, bool> errors = {};
    String? firstErrorField;

    // Validate Full Name
    if (state.formFields['fullName']?.trim().isEmpty ?? true) {
      errors['fullName'] = true;
      firstErrorField ??= 'fullName';
    }

    // Validate Phone Number
    final phone = state.formFields['phone']?.trim() ?? '';
    if (phone.isEmpty) {
      errors['phone'] = true;
      firstErrorField ??= 'phone';
    } else if (phone.length != 10) {
      errors['phone'] = true;
      firstErrorField ??= 'phone';
    }

    // Validate Email
    final email = state.formFields['email']?.trim() ?? '';
    if (email.isEmpty) {
      errors['email'] = true;
      firstErrorField ??= 'email';
    } else if (!_isValidEmail(email)) {
      errors['email'] = true;
      firstErrorField ??= 'email';
    }

    // Validate Date of Birth
    if (state.formFields['dob']?.trim().isEmpty ?? true) {
      errors['dob'] = true;
      firstErrorField ??= 'dob';
    }

    // Validate Doctor Selection
    if (state.selectedDoctor == null) {
      errors['doctor'] = true;
    }

    // Validate Time Slot
    if (state.selectedSlotSplitTimeId == null) {
      errors['timeSlot'] = true;
    }

    String errorMessage = _getErrorMessage(errors);

    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      errorMessage: errorMessage,
      firstErrorField: firstErrorField,
    );
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  String _getErrorMessage(Map<String, bool> errors) {
    if (errors['fullName'] == true) {
      return 'Please enter patient name';
    } else if (errors['phone'] == true) {
      return 'Please enter a valid 10-digit phone number';
    } else if (errors['email'] == true) {
      return 'Please enter a valid email address';
    } else if (errors['dob'] == true) {
      return 'Please enter date of birth';
    } else if (errors['doctor'] == true) {
      return 'Please select a doctor';
    } else if (errors['timeSlot'] == true) {
      return 'Please select an appointment time slot';
    }
    return 'Please fill all required fields';
  }

  List<DaySlot> _getMatchingDaySlots(DoctorSlotsResponse? response) {
    if (response == null || response.doctorSlots.isEmpty) {
      return [];
    }

    final String dayName = DateFormat('EEEE').format(state.selectedDate);
    List<DaySlot> matchingDaySlots = [];

    for (var doctorSlot in response.doctorSlots) {
      for (var daySlot in doctorSlot.daySlots) {
        if (daySlot.day == dayName && _isDateInRange(state.selectedDate, daySlot.startSlotDate, daySlot.endSlotDate)) {
          matchingDaySlots.add(daySlot);
        }
      }
    }

    return matchingDaySlots;
  }

  bool _isDateInRange(DateTime date, String startDateStr, String endDateStr) {
    try {
      DateTime startDate = DateTime.parse(startDateStr.split('+')[0]);
      DateTime endDate = DateTime.parse(endDateStr.split('+')[0]);

      return (date.isAtSameMomentAs(startDate) || date.isAfter(startDate)) &&
          (date.isAtSameMomentAs(endDate) || date.isBefore(endDate));
    } catch (e) {
      print('Error parsing date range: $e');
      return false;
    }
  }

  int _getTotalAvailableSlots(List<DaySlot> daySlots) {
    int totalSlots = 0;
    for (var daySlot in daySlots) {
      for (var slotTime in daySlot.slotTimes) {
        totalSlots += slotTime.slotSplitTimes.where((split) => split.isAvailable).length;
      }
    }
    return totalSlots;
  }

  Future<int?> _getHospitalId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('hospital_id');
  }
}

class ValidationResult {
  final bool isValid;
  final Map<String, bool> errors;
  final String errorMessage;
  final String? firstErrorField;

  ValidationResult({
    required this.isValid,
    required this.errors,
    required this.errorMessage,
    this.firstErrorField,
  });
}