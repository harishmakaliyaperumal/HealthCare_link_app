import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';

import '../../data/models/feach_doctor.dart';

abstract class FormFillEvent extends Equatable {
  const FormFillEvent();

  @override
  List<Object?> get props => [];
}

class InitializeFormEvent extends FormFillEvent {
  final Map<String, dynamic>? formData;

  const InitializeFormEvent(this.formData);

  @override
  List<Object?> get props => [formData];
}

class LoadDoctorsEvent extends FormFillEvent {}

class UpdateFormFieldEvent extends FormFillEvent {
  final String fieldName;
  final String value;

  const UpdateFormFieldEvent(this.fieldName, this.value);

  @override
  List<Object> get props => [fieldName, value];
}

class SelectDoctorEvent extends FormFillEvent {
  final Doctor doctor;

  const SelectDoctorEvent(this.doctor);

  @override
  List<Object> get props => [doctor];
}

class SelectDateEvent extends FormFillEvent {
  final DateTime date;

  const SelectDateEvent(this.date);

  @override
  List<Object> get props => [date];
}

class LoadDoctorSlotsEvent extends FormFillEvent {}

class SelectTimeSlotEvent extends FormFillEvent {
  final int daySlotId;
  final int slotTimeId;
  final int slotSplitTimeId;
  final String startTime;
  final String endTime;

  const SelectTimeSlotEvent({
    required this.daySlotId,
    required this.slotTimeId,
    required this.slotSplitTimeId,
    required this.startTime,
    required this.endTime,
  });

  @override
  List<Object> get props => [daySlotId, slotTimeId, slotSplitTimeId, startTime, endTime];
}

class UploadFilesEvent extends FormFillEvent {
  final List<PlatformFile> files;

  const UploadFilesEvent(this.files);

  @override
  List<Object> get props => [files];
}

class RemoveFileEvent extends FormFillEvent {
  final int index;

  const RemoveFileEvent(this.index);

  @override
  List<Object> get props => [index];
}

class SubmitFormEvent extends FormFillEvent {}

class ClearFieldErrorEvent extends FormFillEvent {
  final String fieldName;

  const ClearFieldErrorEvent(this.fieldName);

  @override
  List<Object> get props => [fieldName];
}