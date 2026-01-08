// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';
//
// import '../../../data/models/feach_doctor.dart';
// import '../../../data/models/slot_models.dart';
// import '../../bloc/form_bloc.dart';
// import '../../bloc/form_event.dart';
// import '../../bloc/form_state.dart';
//
//
//
// class Form extends StatefulWidget {
//   const Form({Key? key}) : super(key: key);
//
//   @override
//   State<Form> createState() => _FormState();
// }
//
// class _FormState extends State<Form> {
//   final _formKey = GlobalKey<FormState>();
//   final ScrollController _scrollController = ScrollController();
//
//   @override
//   void dispose() {
//     _scrollController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Book Appointment'),
//         elevation: 0,
//         backgroundColor: Theme.of(context).primaryColor,
//         foregroundColor: Colors.white,
//       ),
//       body: BlocConsumer<FormFillBloc, FormFillState>(
//         listener: (context, state) {
//           if (state.status == FormStatus.success) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(
//                 content: Text(state.successMessage ?? 'Success'),
//                 backgroundColor: Colors.green,
//               ),
//             );
//             Navigator.of(context).pop();
//           } else if (state.status == FormStatus.error) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(
//                 content: Text(state.errorMessage ?? 'An error occurred'),
//                 backgroundColor: Colors.red,
//               ),
//             );
//           }
//         },
//         builder: (context, state) {
//           return Form(
//             key: _formKey,
//             child: SingleChildScrollView(
//               controller: _scrollController,
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Patient Information Section
//                   _buildSectionHeader('Patient Information'),
//                   const SizedBox(height: 16),
//                   PatientInfoSection(state: state),
//
//                   const SizedBox(height: 24),
//
//                   // Doctor Selection Section
//                   _buildSectionHeader('Doctor Selection'),
//                   const SizedBox(height: 16),
//                   DoctorSelectionSection(state: state),
//
//                   const SizedBox(height: 24),
//
//                   // Date & Time Selection
//                   if (state.selectedDoctor != null) ...[
//                     _buildSectionHeader('Appointment Date & Time'),
//                     const SizedBox(height: 16),
//                     DateTimeSelectionSection(state: state),
//                     const SizedBox(height: 24),
//                   ],
//
//                   // Additional Information
//                   _buildSectionHeader('Additional Information'),
//                   const SizedBox(height: 16),
//                   AdditionalInfoSection(state: state),
//
//                   const SizedBox(height: 24),
//
//                   // File Upload Section
//                   _buildSectionHeader('Medical Documents (Optional)'),
//                   const SizedBox(height: 16),
//                   FileUploadSection(state: state),
//
//                   const SizedBox(height: 32),
//
//                   // Submit Button
//                   SubmitButton(state: state),
//
//                   const SizedBox(height: 16),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   Widget _buildSectionHeader(String title) {
//     return Text(
//       title,
//       style: const TextStyle(
//         fontSize: 18,
//         fontWeight: FontWeight.bold,
//         color: Colors.black87,
//       ),
//     );
//   }
// }
//
// // Patient Information Section
// class PatientInfoSection extends StatelessWidget {
//   final FormFillState state;
//
//   const PatientInfoSection({Key? key, required this.state}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         // Full Name
//         CustomTextField(
//           label: 'Full Name *',
//           value: state.formFields['fullName'] ?? '',
//           hasError: state.fieldErrors['fullName'] ?? false,
//           onChanged: (value) => context.read<FormFillBloc>().add(
//             UpdateFormFieldEvent(fieldName: 'fullName', value: value),
//           ),
//         ),
//         const SizedBox(height: 16),
//
//         // Date of Birth and Age
//         Row(
//           children: [
//             Expanded(
//               flex: 2,
//               child: CustomTextField(
//                 label: 'Date of Birth *',
//                 value: state.formFields['dob'] ?? '',
//                 hasError: state.fieldErrors['dob'] ?? false,
//                 isDateField: true,
//                 onChanged: (value) => context.read<FormFillBloc>().add(
//                   UpdateFormFieldEvent(fieldName: 'dob', value: value),
//                 ),
//                 onTap: () => _selectDate(context),
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: CustomTextField(
//                 label: 'Age',
//                 value: state.formFields['age'] ?? '',
//                 enabled: false,
//                 onChanged: (value) {},
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 16),
//
//         // Gender Selection
//         GenderSelectionWidget(
//           selectedGender: state.selectedGender,
//           onGenderChanged: (gender) => context.read<FormFillBloc>().add(
//             UpdateFormFieldEvent(fieldName: 'gender', value: gender),
//           ),
//         ),
//         const SizedBox(height: 16),
//
//         // Phone Number
//         CustomTextField(
//           label: 'Phone Number *',
//           value: state.formFields['phone'] ?? '',
//           hasError: state.fieldErrors['phone'] ?? false,
//           keyboardType: TextInputType.phone,
//           onChanged: (value) => context.read<FormFillBloc>().add(
//             UpdateFormFieldEvent(fieldName: 'phone', value: value),
//           ),
//         ),
//         const SizedBox(height: 16),
//
//         // Email
//         CustomTextField(
//           label: 'Email Address *',
//           value: state.formFields['email'] ?? '',
//           hasError: state.fieldErrors['email'] ?? false,
//           keyboardType: TextInputType.emailAddress,
//           onChanged: (value) => context.read<FormFillBloc>().add(
//             UpdateFormFieldEvent(fieldName: 'email', value: value),
//           ),
//         ),
//         const SizedBox(height: 16),
//
//         // Address
//         CustomTextField(
//           label: 'Residential Address',
//           value: state.formFields['address'] ?? '',
//           maxLines: 3,
//           onChanged: (value) => context.read<FormFillBloc>().add(
//             UpdateFormFieldEvent(fieldName: 'address', value: value),
//           ),
//         ),
//         const SizedBox(height: 16),
//
//         // Emergency Contact
//         CustomTextField(
//           label: 'Emergency Contact',
//           value: state.formFields['emergencyContact'] ?? '',
//           keyboardType: TextInputType.phone,
//           onChanged: (value) => context.read<FormFillBloc>().add(
//             UpdateFormFieldEvent(fieldName: 'emergencyContact', value: value),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Future<void> _selectDate(BuildContext context) async {
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now().subtract(const Duration(days: 365 * 25)),
//       firstDate: DateTime.now().subtract(const Duration(days: 365 * 100)),
//       lastDate: DateTime.now(),
//     );
//
//     if (picked != null) {
//       final formattedDate = DateFormat('dd/MM/yyyy').format(picked);
//       context.read<FormFillBloc>().add(
//         UpdateFormFieldEvent(fieldName: 'dob', value: formattedDate),
//       );
//     }
//   }
// }
//
// // Doctor Selection Section
// class DoctorSelectionSection extends StatelessWidget {
//   final FormFillState state;
//
//   const DoctorSelectionSection({Key? key, required this.state}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     if (state.isLoadingDoctors) {
//       return const Center(
//         child: Padding(
//           padding: EdgeInsets.all(32.0),
//           child: CircularProgressIndicator(),
//         ),
//       );
//     }
//
//     if (state.doctors.isEmpty) {
//       return Card(
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             children: [
//               Icon(Icons.info_outline, size: 48, color: Colors.grey[600]),
//               const SizedBox(height: 8),
//               Text(
//                 'No doctors available',
//                 style: TextStyle(color: Colors.grey[600], fontSize: 16),
//               ),
//               const SizedBox(height: 8),
//               ElevatedButton(
//                 onPressed: () => context.read<FormFillBloc>().add(LoadDoctorsEvent()),
//                 child: const Text('Retry'),
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//
//     return Column(
//       children: [
//         if (state.fieldErrors['doctor'] ?? false)
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(12),
//             margin: const EdgeInsets.only(bottom: 16),
//             decoration: BoxDecoration(
//               color: Colors.red[50],
//               border: Border.all(color: Colors.red[300]!),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: const Text(
//               'Please select a doctor',
//               style: TextStyle(color: Colors.red, fontSize: 14),
//             ),
//           ),
//         ...state.doctors.map((doctor) => DoctorCard(
//           doctor: doctor,
//           isSelected: state.selectedDoctor?.id == doctor.id,
//           onTap: () => context.read<FormFillBloc>().add(SelectDoctorEvent(doctor: doctor)),
//         )).toList(),
//       ],
//     );
//   }
// }
//
// // Date Time Selection Section
// class DateTimeSelectionSection extends StatelessWidget {
//   final FormFillState state;
//
//   const DateTimeSelectionSection({Key? key, required this.state}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Date Selection
//         const Text(
//           'Select Date',
//           style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
//         ),
//         const SizedBox(height: 8),
//         DateSelectionWidget(
//           selectedDate: state.selectedDate,
//           onDateSelected: (date) => context.read<FormFillBloc>().add(SelectDateEvent(date: date)),
//         ),
//
//         const SizedBox(height: 24),
//
//         // Time Slots
//         if (state.selectedDate != null) ...[
//           const Text(
//             'Available Time Slots',
//             style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
//           ),
//           const SizedBox(height: 8),
//           TimeSlotSelection(state: state),
//         ],
//       ],
//     );
//   }
// }
//
// // Additional Information Section
// class AdditionalInfoSection extends StatelessWidget {
//   final FormFillState state;
//
//   const AdditionalInfoSection({Key? key, required this.state}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         // Emergency Contact Name
//         CustomTextField(
//           label: 'Emergency Contact Name',
//           value: state.formFields['emergencyName'] ?? '',
//           onChanged: (value) => context.read<FormFillBloc>().add(
//             UpdateFormFieldEvent(fieldName: 'emergencyName', value: value),
//           ),
//         ),
//         const SizedBox(height: 16),
//
//         // Current Address
//         CustomTextField(
//           label: 'Current Address (if different)',
//           value: state.formFields['currentAddress'] ?? '',
//           maxLines: 3,
//           onChanged: (value) => context.read<FormFillBloc>().add(
//             UpdateFormFieldEvent(fieldName: 'currentAddress', value: value),
//           ),
//         ),
//         const SizedBox(height: 16),
//
//         // Policy Number
//         CustomTextField(
//           label: 'Insurance Policy Number',
//           value: state.formFields['policyNumber'] ?? '',
//           onChanged: (value) => context.read<FormFillBloc>().add(
//             UpdateFormFieldEvent(fieldName: 'policyNumber', value: value),
//           ),
//         ),
//         const SizedBox(height: 16),
//
//         // Patient Notes
//         CustomTextField(
//           label: 'Additional Notes/Symptoms',
//           value: state.formFields['patientNotes'] ?? '',
//           maxLines: 4,
//           onChanged: (value) => context.read<FormFillBloc>().add(
//             UpdateFormFieldEvent(fieldName: 'patientNotes', value: value),
//           ),
//         ),
//         const SizedBox(height: 16),
//
//         // Disability Checkbox
//         DisabilityCheckbox(
//           hasDisability: state.hasDisability,
//           onChanged: (value) => context.read<FormFillBloc>().add(
//             UpdateFormFieldEvent(fieldName: 'hasDisability', value: value.toString()),
//           ),
//         ),
//       ],
//     );
//   }
// }
//
// // File Upload Section
// class FileUploadSection extends StatelessWidget {
//   final FormFillState state;
//
//   const FileUploadSection({Key? key, required this.state}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         ElevatedButton.icon(
//           onPressed: () => _pickFiles(context),
//           icon: const Icon(Icons.attach_file),
//           label: const Text('Upload Documents'),
//           style: ElevatedButton.styleFrom(
//             backgroundColor: Colors.grey[100],
//             foregroundColor: Colors.black87,
//             side: BorderSide(color: Colors.grey[300]!),
//           ),
//         ),
//         const SizedBox(height: 16),
//
//         if (state.uploadedFiles.isNotEmpty) ...[
//           const Text(
//             'Uploaded Files:',
//             style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
//           ),
//           const SizedBox(height: 8),
//           ...state.uploadedFiles.asMap().entries.map((entry) {
//             final index = entry.key;
//             final file = entry.value;
//             return FileItem(
//               file: file,
//               onRemove: () => context.read<FormFillBloc>().add(RemoveFileEvent(index: index)),
//             );
//           }).toList(),
//         ],
//       ],
//     );
//   }
//
//   Future<void> _pickFiles(BuildContext context) async {
//     final result = await FilePicker.platform.pickFiles(
//       allowMultiple: true,
//       type: FileType.custom,
//       allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf', 'doc', 'docx'],
//     );
//
//     if (result != null) {
//       context.read<FormFillBloc>().add(UploadFilesEvent(files: result.files));
//     }
//   }
// }
//
// // Submit Button
// class SubmitButton extends StatelessWidget {
//   final FormFillState state;
//
//   const SubmitButton({Key? key, required this.state}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       width: double.infinity,
//       height: 50,
//       child: ElevatedButton(
//         onPressed: state.isSubmitting ? null : () {
//           context.read<FormFillBloc>().add(SubmitFormEvent());
//         },
//         style: ElevatedButton.styleFrom(
//           backgroundColor: Theme.of(context).primaryColor,
//           foregroundColor: Colors.white,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(8),
//           ),
//         ),
//         child: state.isSubmitting
//             ? const SizedBox(
//           height: 20,
//           width: 20,
//           child: CircularProgressIndicator(
//             strokeWidth: 2,
//             valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//           ),
//         )
//             : const Text(
//           'Book Appointment',
//           style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
//         ),
//       ),
//     );
//   }
// }
//
// // Custom Text Field Widget
// class CustomTextField extends StatelessWidget {
//   final String label;
//   final String value;
//   final bool hasError;
//   final bool enabled;
//   final bool isDateField;
//   final int maxLines;
//   final TextInputType? keyboardType;
//   final Function(String) onChanged;
//   final VoidCallback? onTap;
//
//   const CustomTextField({
//     Key? key,
//     required this.label,
//     required this.value,
//     this.hasError = false,
//     this.enabled = true,
//     this.isDateField = false,
//     this.maxLines = 1,
//     this.keyboardType,
//     required this.onChanged,
//     this.onTap,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: 14,
//             fontWeight: FontWeight.w500,
//             color: hasError ? Colors.red : Colors.black87,
//           ),
//         ),
//         const SizedBox(height: 8),
//         TextFormField(
//           initialValue: value,
//           enabled: enabled,
//           maxLines: maxLines,
//           keyboardType: keyboardType,
//           readOnly: isDateField,
//           onTap: onTap,
//           onChanged: onChanged,
//           decoration: InputDecoration(
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: BorderSide(
//                 color: hasError ? Colors.red : Colors.grey[300]!,
//               ),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: BorderSide(
//                 color: hasError ? Colors.red : Colors.grey[300]!,
//               ),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: BorderSide(
//                 color: hasError ? Colors.red : Theme.of(context).primaryColor,
//                 width: 2,
//               ),
//             ),
//             filled: !enabled,
//             fillColor: enabled ? null : Colors.grey[100],
//             suffixIcon: isDateField ? const Icon(Icons.calendar_today) : null,
//           ),
//         ),
//       ],
//     );
//   }
// }
//
// // Gender Selection Widget
// class GenderSelectionWidget extends StatelessWidget {
//   final String? selectedGender;
//   final Function(String) onGenderChanged;
//
//   const GenderSelectionWidget({
//     Key? key,
//     this.selectedGender,
//     required this.onGenderChanged,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Gender',
//           style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
//         ),
//         const SizedBox(height: 8),
//         Row(
//           children: [
//             Expanded(
//               child: RadioListTile<String>(
//                 title: const Text('Male'),
//                 value: 'Male',
//                 groupValue: selectedGender,
//                 onChanged: (value) => onGenderChanged(value!),
//                 contentPadding: EdgeInsets.zero,
//               ),
//             ),
//             Expanded(
//               child: RadioListTile<String>(
//                 title: const Text('Female'),
//                 value: 'Female',
//                 groupValue: selectedGender,
//                 onChanged: (value) => onGenderChanged(value!),
//                 contentPadding: EdgeInsets.zero,
//               ),
//             ),
//             Expanded(
//               child: RadioListTile<String>(
//                 title: const Text('Other'),
//                 value: 'Other',
//                 groupValue: selectedGender,
//                 onChanged: (value) => onGenderChanged(value!),
//                 contentPadding: EdgeInsets.zero,
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }
// }
//
// // Doctor Card Widget
// class DoctorCard extends StatelessWidget {
//   final Doctor doctor;
//   final bool isSelected;
//   final VoidCallback onTap;
//
//   const DoctorCard({
//     Key? key,
//     required this.doctor,
//     required this.isSelected,
//     required this.onTap,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 8),
//       elevation: isSelected ? 3 : 1,
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(8),
//         child: Container(
//           padding: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(8),
//             border: isSelected
//                 ? Border.all(color: Theme.of(context).primaryColor, width: 2)
//                 : null,
//           ),
//           child: Row(
//             children: [
//               CircleAvatar(
//                 radius: 30,
//                 backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
//                 child: Text(
//                   '${doctor.firstname[0]}${doctor.lastName[0]}',
//                   style: TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                     color: Theme.of(context).primaryColor,
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 16),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Dr. ${doctor.firstname} ${doctor.lastName}',
//                       style: const TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     if (doctor.specialization?.isNotEmpty ?? false) ...[
//                       const SizedBox(height: 4),
//                       Text(
//                         doctor.specialization!,
//                         style: TextStyle(
//                           fontSize: 14,
//                           color: Colors.grey[600],
//                         ),
//                       ),
//                     ],
//                     if (doctor.experience != null) ...[
//                       const SizedBox(height: 4),
//                       Text(
//                         '${doctor.experience} years experience',
//                         style: TextStyle(
//                           fontSize: 14,
//                           color: Colors.grey[600],
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//               ),
//               if (isSelected)
//                 Icon(
//                   Icons.check_circle,
//                   color: Theme.of(context).primaryColor,
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// // Date Selection Widget
// class DateSelectionWidget extends StatelessWidget {
//   final DateTime selectedDate;
//   final Function(DateTime) onDateSelected;
//
//   const DateSelectionWidget({
//     Key? key,
//     required this.selectedDate,
//     required this.onDateSelected,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       height: 80,
//       child: ListView.builder(
//         scrollDirection: Axis.horizontal,
//         itemCount: 14, // Show next 14 days
//         itemBuilder: (context, index) {
//           final date = DateTime.now().add(Duration(days: index));
//           final isSelected = date.day == selectedDate.day &&
//               date.month == selectedDate.month &&
//               date.year == selectedDate.year;
//
//           return GestureDetector(
//             onTap: () => onDateSelected(date),
//             child: Container(
//               width: 60,
//               margin: const EdgeInsets.only(right: 8),
//               decoration: BoxDecoration(
//                 color: isSelected
//                     ? Theme.of(context).primaryColor
//                     : Colors.grey[100],
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(
//                   color: isSelected
//                       ? Theme.of(context).primaryColor
//                       : Colors.grey[300]!,
//                 ),
//               ),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Text(
//                     DateFormat('EEE').format(date),
//                     style: TextStyle(
//                       fontSize: 12,
//                       color: isSelected ? Colors.white : Colors.grey[600],
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     date.day.toString(),
//                     style: TextStyle(
//                       fontSize: 18,
//                       color: isSelected ? Colors.white : Colors.black87,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   Text(
//                     DateFormat('MMM').format(date),
//                     style: TextStyle(
//                       fontSize: 12,
//                       color: isSelected ? Colors.white : Colors.grey[600],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
//
// // Time Slot Selection Widget
// class TimeSlotSelection extends StatelessWidget {
//   final FormFillState state;
//
//   const TimeSlotSelection({Key? key, required this.state}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     if (state.isLoadingSlots) {
//       return const Center(
//         child: Padding(
//           padding: EdgeInsets.all(32.0),
//           child: CircularProgressIndicator(),
//         ),
//       );
//     }
//
//     if (state.doctorSlotsResponse == null) {
//       return const SizedBox.shrink();
//     }
//
//     final matchingSlots = _getMatchingDaySlots();
//
//     if (matchingSlots.isEmpty) {
//       return Card(
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             children: [
//               Icon(Icons.schedule, size: 48, color: Colors.grey[600]),
//               const SizedBox(height: 8),
//               Text(
//                 'No slots available for this date',
//                 style: TextStyle(color: Colors.grey[600], fontSize: 16),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 8),
//               const Text(
//                 'Please select another date',
//                 style: TextStyle(color: Colors.grey, fontSize: 14),
//                 textAlign: TextAlign.center,
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         if (state.fieldErrors['timeSlot'] ?? false)
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(12),
//             margin: const EdgeInsets.only(bottom: 16),
//             decoration: BoxDecoration(
//               color: Colors.red[50],
//               border: Border.all(color: Colors.red[300]!),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: const Text(
//               'Please select an appointment time slot',
//               style: TextStyle(color: Colors.red, fontSize: 14),
//             ),
//           ),
//         ...matchingSlots.map((daySlot) => Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               '${daySlot.day} Slots',
//               style: const TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//             const SizedBox(height: 8),
//             ...daySlot.slotTimes.map((slotTime) => Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   '${slotTime.slotStartTime} - ${slotTime.slotEndTime}',
//                   style: const TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w500,
//                     color: Colors.black87,
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Wrap(
//                   spacing: 8,
//                   runSpacing: 8,
//                   children: slotTime.slotSplitTimes
//                       .where((split) => split.isAvailable)
//                       .map((split) => TimeSlotChip(
//                     daySlotId: daySlot.id,
//                     slotTimeId: slotTime.id,
//                     splitTime: split,
//                     isSelected: state.selectedSlotSplitTimeId == split.id,
//                   ))
//                       .toList(),
//                 ),
//                 const SizedBox(height: 16),
//               ],
//             )).toList(),
//           ],
//         )).toList(),
//       ],
//     );
//   }
//
//   List<DaySlot> _getMatchingDaySlots() {
//     if (state.doctorSlotsResponse == null || state.doctorSlotsResponse!.doctorSlots.isEmpty) {
//       return [];
//     }
//
//     final String dayName = DateFormat('EEEE').format(state.selectedDate);
//     List<DaySlot> matchingDaySlots = [];
//
//     for (var doctorSlot in state.doctorSlotsResponse!.doctorSlots) {
//       for (var daySlot in doctorSlot.daySlots) {
//         if (daySlot.day == dayName && _isDateInRange(state.selectedDate, daySlot.startSlotDate, daySlot.endSlotDate)) {
//           matchingDaySlots.add(daySlot);
//         }
//       }
//     }
//
//     return matchingDaySlots;
//   }
//
//   bool _isDateInRange(DateTime date, String startDateStr, String endDateStr) {
//     try {
//       DateTime startDate = DateTime.parse(startDateStr.split('+')[0]);
//       DateTime endDate = DateTime.parse(endDateStr.split('+')[0]);
//
//       return (date.isAtSameMomentAs(startDate) || date.isAfter(startDate)) &&
//           (date.isAtSameMomentAs(endDate) || date.isBefore(endDate));
//     } catch (e) {
//       print('Error parsing date range: $e');
//       return false;
//     }
//   }
// }
//
// // Time Slot Chip Widget
// class TimeSlotChip extends StatelessWidget {
//   final int daySlotId;
//   final int slotTimeId;
//   final SlotSplitTime splitTime;
//   final bool isSelected;
//
//   const TimeSlotChip({
//     Key? key,
//     required this.daySlotId,
//     required this.slotTimeId,
//     required this.splitTime,
//     required this.isSelected,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () {
//         context.read<FormFillBloc>().add(
//           SelectTimeSlotEvent(
//             daySlotId: daySlotId,
//             slotTimeId: slotTimeId,
//             slotSplitTimeId: splitTime.id,
//             startTime: splitTime.splitStartTime,
//             endTime: splitTime.splitEndTime,
//           ),
//         );
//       },
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//         decoration: BoxDecoration(
//           color: isSelected
//               ? Theme.of(context).primaryColor
//               : Colors.grey[100],
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(
//             color: isSelected
//                 ? Theme.of(context).primaryColor
//                 : Colors.grey[300]!,
//           ),
//         ),
//         child: Text(
//           '${splitTime.splitStartTime} - ${splitTime.splitEndTime}',
//           style: TextStyle(
//             fontSize: 12,
//             color: isSelected ? Colors.white : Colors.black87,
//             fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// // Disability Checkbox Widget
// class DisabilityCheckbox extends StatelessWidget {
//   final bool hasDisability;
//   final Function(bool) onChanged;
//
//   const DisabilityCheckbox({
//     Key? key,
//     required this.hasDisability,
//     required this.onChanged,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         Checkbox(
//           value: hasDisability,
//           onChanged: (value) => onChanged(value ?? false),
//           activeColor: Theme.of(context).primaryColor,
//         ),
//         const Expanded(
//           child: Text(
//             'Patient has a disability requiring special assistance',
//             style: TextStyle(fontSize: 14),
//           ),
//         ),
//       ],
//     );
//   }
// }
//
// // File Item Widget
// class FileItem extends StatelessWidget {
//   final PlatformFile file;
//   final VoidCallback onRemove;
//
//   const FileItem({
//     Key? key,
//     required this.file,
//     required this.onRemove,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 8),
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Row(
//           children: [
//             Icon(
//               _getFileIcon(),
//               color: Theme.of(context).primaryColor,
//               size: 24,
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     file.name,
//                     style: const TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w500,
//                     ),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                   const SizedBox(height: 2),
//                   Text(
//                     _formatFileSize(file.size),
//                     style: TextStyle(
//                       fontSize: 12,
//                       color: Colors.grey[600],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             IconButton(
//               onPressed: onRemove,
//               icon: const Icon(Icons.close, color: Colors.red),
//               iconSize: 20,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   IconData _getFileIcon() {
//     final extension = file.extension?.toLowerCase();
//     switch (extension) {
//       case 'pdf':
//         return Icons.picture_as_pdf;
//       case 'doc':
//       case 'docx':
//         return Icons.description;
//       case 'jpg':
//       case 'jpeg':
//       case 'png':
//         return Icons.image;
//       default:
//         return Icons.attach_file;
//     }
//   }
//
//   String _formatFileSize(int bytes) {
//     if (bytes < 1024) {
//       return '$bytes B';
//     } else if (bytes < 1024 * 1024) {
//       return '${(bytes / 1024).toStringAsFixed(1)} KB';
//     } else {
//       return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
//     }
//   }
// }
//
// // Relationship Type Selection Widget
// class RelationshipTypeSelection extends StatelessWidget {
//   final String? selectedRelationshipType;
//   final Function(String) onRelationshipTypeChanged;
//
//   const RelationshipTypeSelection({
//     Key? key,
//     this.selectedRelationshipType,
//     required this.onRelationshipTypeChanged,
//   }) : super(key: key);
//
//   final List<String> relationshipTypes = const [
//     'Spouse',
//     'Parent',
//     'Child',
//     'Sibling',
//     'Friend',
//     'Guardian',
//     'Other',
//   ];
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Relationship to Patient',
//           style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
//         ),
//         const SizedBox(height: 8),
//         DropdownButtonFormField<String>(
//           value: selectedRelationshipType,
//           decoration: InputDecoration(
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: BorderSide(color: Colors.grey[300]!),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: BorderSide(color: Colors.grey[300]!),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: BorderSide(
//                 color: Theme.of(context).primaryColor,
//                 width: 2,
//               ),
//             ),
//           ),
//           items: relationshipTypes.map((type) {
//             return DropdownMenuItem<String>(
//               value: type,
//               child: Text(type),
//             );
//           }).toList(),
//           onChanged: (value) {
//             if (value != null) {
//               onRelationshipTypeChanged(value);
//             }
//           },
//           hint: const Text('Select relationship'),
//         ),
//       ],
//     );
//   }
// }
//
// // Success Message Widget
// class SuccessMessageWidget extends StatelessWidget {
//   final String message;
//
//   const SuccessMessageWidget({Key? key, required this.message}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(12),
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         color: Colors.green[50],
//         border: Border.all(color: Colors.green[300]!),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Row(
//         children: [
//           Icon(Icons.check_circle, color: Colors.green[600], size: 20),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Text(
//               message,
//               style: TextStyle(color: Colors.green[700], fontSize: 14),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// // Error Message Widget
// class ErrorMessageWidget extends StatelessWidget {
//   final String message;
//
//   const ErrorMessageWidget({Key? key, required this.message}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(12),
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         color: Colors.red[50],
//         border: Border.all(color: Colors.red[300]!),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Row(
//         children: [
//           Icon(Icons.error, color: Colors.red[600], size: 20),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Text(
//               message,
//               style: TextStyle(color: Colors.red[700], fontSize: 14),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// // Loading Overlay Widget
// class LoadingOverlay extends StatelessWidget {
//   final bool isLoading;
//   final Widget child;
//   final String? loadingText;
//
//   const LoadingOverlay({
//     Key? key,
//     required this.isLoading,
//     required this.child,
//     this.loadingText,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: [
//         child,
//         if (isLoading)
//           Container(
//             color: Colors.black.withOpacity(0.3),
//             child: Center(
//               child: Card(
//                 child: Padding(
//                   padding: const EdgeInsets.all(24),
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       const CircularProgressIndicator(),
//                       if (loadingText != null) ...[
//                         const SizedBox(height: 16),
//                         Text(
//                           loadingText!,
//                           style: const TextStyle(fontSize: 16),
//                         ),
//                       ],
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//       ],
//     );
//   }
// }
