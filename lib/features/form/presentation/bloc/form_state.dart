



import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';

import '../../data/models/feach_doctor.dart';
import '../../data/models/slot_models.dart';

class FormFillState extends Equatable {
  final Map<String, String> formFields;
  final Map<String, bool> fieldErrors;
  final List<Doctor> doctors;
  final Doctor? selectedDoctor;
  final DateTime selectedDate;
  final List<DoctorSlot> doctorSlots;
  final DoctorSlotsResponse? doctorSlotsResponse;
  final bool isLoadingDoctors;
  final bool isLoadingSlots;
  final bool isSubmitting;
  final String? selectedGender;
  final String? selectedRelationshipType;
  final bool hasDisability;
  final List<PlatformFile> uploadedFiles;
  final int? selectedDaySlotId;
  final int? selectedSlotTimeId;
  final int? selectedSlotSplitTimeId;
  final String? selectedStartTime;
  final String? selectedEndTime;
  final String? dobBackendFormat;
  final String? errorMessage;
  final String? successMessage;
  final FormStatus status;




  FormFillState({
    this.formFields = const {},
    this.fieldErrors = const {},
    this.doctors = const [],
    this.selectedDoctor,
    DateTime? selectedDate,
    this.doctorSlots = const [],
    this.doctorSlotsResponse,
    this.isLoadingDoctors = false,
    this.isLoadingSlots = false,
    this.isSubmitting = false,
    this.selectedGender,
    this.selectedRelationshipType,
    this.hasDisability = false,
    this.uploadedFiles = const [],
    this.selectedDaySlotId,
    this.selectedSlotTimeId,
    this.selectedSlotSplitTimeId,
    this.selectedStartTime,
    this.selectedEndTime,
    this.dobBackendFormat,
    this.errorMessage,
    this.successMessage,
    this.status = FormStatus.initial,
  }) : selectedDate = selectedDate ?? DateTime.now();

  FormFillState copyWith({
    Map<String, String>? formFields,
    Map<String, bool>? fieldErrors,
    List<Doctor>? doctors,
    Doctor? selectedDoctor,
    DateTime? selectedDate,
    List<DoctorSlot>? doctorSlots,
    DoctorSlotsResponse? doctorSlotsResponse,
    bool? isLoadingDoctors,
    bool? isLoadingSlots,
    bool? isSubmitting,
    String? selectedGender,
    String? selectedRelationshipType,
    bool? hasDisability,
    List<PlatformFile>? uploadedFiles,
    int? selectedDaySlotId,
    int? selectedSlotTimeId,
    int? selectedSlotSplitTimeId,
    String? selectedStartTime,
    String? selectedEndTime,
    String? dobBackendFormat,
    String? errorMessage,
    String? successMessage,
    FormStatus? status,
    bool clearSelectedDoctor = false,
    bool clearSlotSelection = false,
    bool clearErrors = false,
  }) {
    return FormFillState(
      formFields: formFields ?? this.formFields,
      fieldErrors: clearErrors ? {} : (fieldErrors ?? this.fieldErrors),
      doctors: doctors ?? this.doctors,
      selectedDoctor: clearSelectedDoctor ? null : (selectedDoctor ?? this.selectedDoctor),
      selectedDate: selectedDate ?? this.selectedDate,
      doctorSlots: doctorSlots ?? this.doctorSlots,
      doctorSlotsResponse: doctorSlotsResponse ?? this.doctorSlotsResponse,
      isLoadingDoctors: isLoadingDoctors ?? this.isLoadingDoctors,
      isLoadingSlots: isLoadingSlots ?? this.isLoadingSlots,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      selectedGender: selectedGender ?? this.selectedGender,
      selectedRelationshipType: selectedRelationshipType ?? this.selectedRelationshipType,
      hasDisability: hasDisability ?? this.hasDisability,
      uploadedFiles: uploadedFiles ?? this.uploadedFiles,
      selectedDaySlotId: clearSlotSelection ? null : (selectedDaySlotId ?? this.selectedDaySlotId),
      selectedSlotTimeId: clearSlotSelection ? null : (selectedSlotTimeId ?? this.selectedSlotTimeId),
      selectedSlotSplitTimeId: clearSlotSelection ? null : (selectedSlotSplitTimeId ?? this.selectedSlotSplitTimeId),
      selectedStartTime: clearSlotSelection ? null : (selectedStartTime ?? this.selectedStartTime),
      selectedEndTime: clearSlotSelection ? null : (selectedEndTime ?? this.selectedEndTime),
      dobBackendFormat: dobBackendFormat ?? this.dobBackendFormat,
      errorMessage: errorMessage,
      successMessage: successMessage,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [
    formFields,
    fieldErrors,
    doctors,
    selectedDoctor,
    selectedDate,
    doctorSlots,
    doctorSlotsResponse,
    isLoadingDoctors,
    isLoadingSlots,
    isSubmitting,
    selectedGender,
    selectedRelationshipType,
    hasDisability,
    uploadedFiles,
    selectedDaySlotId,
    selectedSlotTimeId,
    selectedSlotSplitTimeId,
    selectedStartTime,
    selectedEndTime,
    dobBackendFormat,
    errorMessage,
    successMessage,
    status,
  ];
}

enum FormStatus {
  initial,
  loading,
  success,
  error,
  validationError,
}