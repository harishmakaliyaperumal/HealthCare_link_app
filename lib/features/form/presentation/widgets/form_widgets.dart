import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:healthcare_app/features/form/data/models/feach_doctor.dart';
import 'package:healthcare_app/features/form/data/models/slot_models.dart';
import 'package:healthcare_app/features/form/domain/repo/registerimple.dart';
import 'package:healthcare_app/features/home/presentation/home.dart';
import 'package:healthcare_app/features/home/presentation/widgets/doctor.dart';
import 'package:healthcare_app/features/loginscreen/presentation/screens/loginscreen.dart';
import 'package:healthcare_app/features/welcome/presentation/widgets/welcome_widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mime/mime.dart';
import '../../../core/constants/colors.dart';
import '../../../welcome/presentation/screens/welcome_screen.dart'; // For lookupMimeType


class FormFillScreen extends StatefulWidget {
  final Map<String, dynamic>? formData;
  const FormFillScreen({super.key, required this.formData});

  @override
  State<FormFillScreen> createState() => _FormFillScreenState();
}

class _FormFillScreenState extends State<FormFillScreen> {
  // Form controllers
  final  _formKey = GlobalKey<FormState>();
  late Map<String, bool> _fieldErrors;
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _currentAddressController = TextEditingController();
  final TextEditingController _emergencyContactController = TextEditingController();
  final TextEditingController _emergencyNameController = TextEditingController();
  final TextEditingController _policyNumberController = TextEditingController();
  final TextEditingController _patientNotesController = TextEditingController();

  // Dropdown values
  String? _selectedGender;
  String? _selectedRelationshipType;
  bool _hasDisability = false;

  // Doctor & appointment details
  List<Doctor> doctors = [];
  Doctor? _selectedDoctor;
  String? selectedDoctorId;
  DateTime selectedDate = DateTime.now();
  List<DoctorSlot> doctorSlots = [];
  DoctorSlotsResponse? doctorSlotsResponse;
  bool isLoadingSlots = false;
  bool isSubmitting = false;
  bool isVerifyingPhone = false;
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  List<PlatformFile> uploadedFiles = [];

  String? _dobBackendFormat;
  // Selected slot details
  int? selectedDaySlotId;
  int? selectedSlotTimeId;
  int? selectedSlotSplitTimeId;
  String? selectedStartTime;
  String? selectedEndTime;
  final colors = AppColors();





  @override
  void initState() {
    super.initState();
    _loadDoctors();
    selectedDate = DateTime.now();
    _initializeFormData();
    _fieldErrors = {};
  }

  // Add these variables to your class

  FocusNode _fullNameFocus = FocusNode();
  FocusNode _phoneFocus = FocusNode();
  FocusNode _emailFocus = FocusNode();
  FocusNode _dobFocus = FocusNode();




  void _initializeFormData() {
    if (widget.formData != null) {
      // Map the new field names to your form controllers
      _fullNameController.text = widget.formData?["full_name"] ?? '';
      _dobController.text = widget.formData?["date_of_birth"] ?? '';
      _phoneController.text = widget.formData?["contact_number"] ?? '';
      _emailController.text = widget.formData?["email_address"] ?? '';
      _addressController.text = widget.formData?["residential_address"] ?? '';
      _emergencyContactController.text = widget.formData?["phone_number"] ?? '';
      _selectedGender = widget.formData?["patientgender"];

      // Calculate age from DOB if available
      if (_dobController.text.isNotEmpty) {
        try {
          // Handle different date formats (DD/MM/YYYY and YYYY-MM-DD)
          DateTime dob;
          if (_dobController.text.contains('/')) {
            // Handle DD/MM/YYYY format
            final parts = _dobController.text.split('/');
            if (parts.length == 3) {
              dob = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
            } else {
              throw FormatException('Invalid date format');
            }
          } else {
            // Handle YYYY-MM-DD format
            dob = DateFormat('yyyy-MM-dd').parse(_dobController.text);
          }

          final now = DateTime.now();
          int age = now.year - dob.year;
          if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
            age--;
          }
          _ageController.text = age.toString();

          // Convert date to consistent format for display (optional)
          // dobController.text = DateFormat('dd/MM/yyyy').format(dob);

        } catch (e) {
          print('Error calculating age: $e');
        }
      }
    }
  }

  Future<void> _loadDoctors() async {
    final prefs = await SharedPreferences.getInstance();
    final jwt = prefs.getString('jwt');
    final hospitalId = prefs.getInt('hospital_id');

    print("JWT: $jwt");
    print("Hospital ID: $hospitalId");

    if (jwt == null || hospitalId == null) {
      print("JWT or Hospital ID is null. Skipping doctor fetch.");
      return;
    }

    try {
      final fetchedDoctors = await fetchDoctorsWithDio(hospitalId, jwt);
      print("Fetched ${fetchedDoctors.length} doctors");
      setState(() {
        doctors = fetchedDoctors;
      });
    } catch (e) {
      print('Error fetching doctors: $e');
    }
  }

  // demo///
  Future<void> _loadDoctorSlots() async {
    if (_selectedDoctor == null) {
      print("No doctor selected");
      return;
    }

    final selectedDoctorId = _selectedDoctor!.id;

    setState(() {
      isLoadingSlots = true;
      doctorSlotsResponse = null;
      selectedDaySlotId = null;
      selectedSlotTimeId = null;
      selectedSlotSplitTimeId = null;
      selectedStartTime = null;
      selectedEndTime = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final jwt = prefs.getString('jwt');

      if (jwt == null) {
        throw Exception('Authentication token not found');
      }

      final formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);

      print("Loading slots for doctor: ${_selectedDoctor!.firstname} ${_selectedDoctor!.lastName}");
      print("Doctor ID: $selectedDoctorId");
      print("Date: $formattedDate");

      // Call your API to fetch doctor slots
      final response = await fetchDoctorSlots(selectedDoctorId, formattedDate);

      setState(() {
        doctorSlotsResponse = response;
        isLoadingSlots = false;
      });

      print("Successfully loaded doctor slots for ${response.userName} on $formattedDate");

      // Check if slots are available
      final matchingSlots = getMatchingDaySlots();
      if (matchingSlots.isEmpty) {
        _showSnackBar('No slots available for Dr. ${_selectedDoctor!.firstname} ${_selectedDoctor!.lastName} on ${DateFormat('EEEE, MMM d').format(selectedDate)}. Please try another date.');
      } else {
        _showSnackBar('${_getTotalAvailableSlots(matchingSlots)} slots available for ${DateFormat('EEEE, MMM d').format(selectedDate)}');
      }

    } catch (e) {
      print('Error loading doctor slots: $e');
      setState(() {
        isLoadingSlots = false;
        doctorSlotsResponse = null;
      });

      _showSnackBar('Failed to load doctor slots for ${DateFormat('MMM d').format(selectedDate)}. Please try again or select another date.');
    }
  }

// Helper method to count total available slots
  int _getTotalAvailableSlots(List<DaySlot> daySlots) {
    int totalSlots = 0;
    for (var daySlot in daySlots) {
      for (var slotTime in daySlot.slotTimes) {
        totalSlots += slotTime.slotSplitTimes.where((split) => split.isAvailable).length;
      }
    }
    return totalSlots;
  }


  // Get day slots that match the selected date
  List<DaySlot> getMatchingDaySlots() {
    if (doctorSlotsResponse == null || doctorSlotsResponse!.doctorSlots.isEmpty) {
      return [];
    }

    final String dayName = DateFormat('EEEE').format(selectedDate);
    List<DaySlot> matchingDaySlots = [];

    for (var doctorSlot in doctorSlotsResponse!.doctorSlots) {
      for (var daySlot in doctorSlot.daySlots) {
        // Check if the day matches and if the selected date is within the valid date range
        if (daySlot.day == dayName && _isDateInRange(selectedDate, daySlot.startSlotDate, daySlot.endSlotDate)) {
          matchingDaySlots.add(daySlot);
        }
      }
    }

    return matchingDaySlots;
  }

  // Helper to check if date is in range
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

  // Function to pick a date
  Future<void> _selectDateOfBirth(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(Duration(days: 365 * 18)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      // Display format (dd/MM/yyyy)
      final displayFormat = DateFormat('dd/MM/yyyy').format(picked);
      _dobController.text = displayFormat;

      // Save backend format (yyyy-MM-dd)
      _dobBackendFormat = DateFormat('yyyy-MM-dd').format(picked);

      // Calculate and display age
      final now = DateTime.now();
      int age = now.year - picked.year;
      if (now.month < picked.month || (now.month == picked.month && now.day < picked.day)) {
        age--;
      }
      _ageController.text = age.toString();
    }
  }



// Enhanced validation method with visual feedback
  bool _validateForm() {
    // Clear previous errors
    _fieldErrors.clear();

    bool isValid = true;
    String? firstErrorField;

    // Validate Full Name
    if (_fullNameController.text.trim().isEmpty) {
      _fieldErrors['fullName'] = true;
      if (firstErrorField == null) firstErrorField = 'fullName';
      isValid = false;
    }

    // Validate Phone Number
    if (_phoneController.text.trim().isEmpty) {
      _fieldErrors['phone'] = true;
      if (firstErrorField == null) firstErrorField = 'phone';
      isValid = false;
    } else if (_phoneController.text.trim().length != 10) {
      _fieldErrors['phone'] = true;
      if (firstErrorField == null) firstErrorField = 'phone';
      isValid = false;
    }

    // Validate Email
    if (_emailController.text.trim().isEmpty) {
      _fieldErrors['email'] = true;
      if (firstErrorField == null) firstErrorField = 'email';
      isValid = false;
    } else if (!_isValidEmail(_emailController.text.trim())) {
      _fieldErrors['email'] = true;
      if (firstErrorField == null) firstErrorField = 'email';
      isValid = false;
    }

    // Validate Date of Birth
    if (_dobController.text.trim().isEmpty) {
      _fieldErrors['dob'] = true;
      if (firstErrorField == null) firstErrorField = 'dob';
      isValid = false;
    }

    // // Validate Gender
    // if (_selectedGender == null) {
    //   _fieldErrors['gender'] = true;
    //   isValid = false;
    // }

    // // Validate Relationship
    // if (_selectedRelationshipType == null) {
    //   _fieldErrors['relationship'] = true;
    //   isValid = false;
    // }

    // Validate Doctor Selection
    if (_selectedDoctor == null) {
      _fieldErrors['doctor'] = true;
      isValid = false;
    }

    // Validate Time Slot
    if (selectedSlotSplitTimeId == null) {
      _fieldErrors['timeSlot'] = true;
      isValid = false;
    }

    // // Validate Emergency Contact
    // if (_emergencyContactController.text.trim().isEmpty) {
    //   _fieldErrors['emergencyContact'] = true;
    //   isValid = false;
    // } else if (_emergencyContactController.text.trim().length != 10) {
    //   _fieldErrors['emergencyContact'] = true;
    //   isValid = false;
    // }

    // Update UI to show errors
    setState(() {});

    if (!isValid) {
      // Focus on first error field and scroll to it
      _focusFirstErrorField(firstErrorField);

      // Show appropriate error message
      String errorMessage = _getErrorMessage();
      _showSnackBar(errorMessage);

      return false;
    }

    return true;
  }


  // Focus on the first error field
  void _focusFirstErrorField(String? fieldName) {
    if (fieldName == null) return;

    switch (fieldName) {
      case 'fullName':
        _fullNameFocus.requestFocus();
        break;
      case 'phone':
        _phoneFocus.requestFocus();
        break;
      case 'email':
        _emailFocus.requestFocus();
        break;
      case 'dob':
        _dobFocus.requestFocus();
        break;
    }
  }

// Helper method to validate email format
  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }


  // Get appropriate error message based on validation failures
  String _getErrorMessage() {
    if (_fieldErrors['fullName'] == true) {
      return 'Please enter patient name';
    } else if (_fieldErrors['phone'] == true) {
      return 'Please enter a valid 10-digit phone number';
    } else if (_fieldErrors['email'] == true) {
      return 'Please enter a valid email address';
    } else if (_fieldErrors['dob'] == true) {
      return 'Please enter date of birth';
    } else if (_fieldErrors['gender'] == true) {
      return 'Please select gender';
    } else if (_fieldErrors['relationship'] == true) {
      return 'Please select relationship';
    } else if (_fieldErrors['doctor'] == true) {
      return 'Please select a doctor';
    } else if (_fieldErrors['timeSlot'] == true) {
      return 'Please select an appointment time slot';
    } else if (_fieldErrors['emergencyContact'] == true) {
      return 'Please enter a valid emergency contact number';
    }
    return 'Please fill all required fields';
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message))
    );
  }


  Future<void> _selectAppointmentDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate.isBefore(DateTime.now()) ? DateTime.now() : selectedDate,
      firstDate: DateTime.now(), // Only allow current date and future dates
      lastDate: DateTime.now().add(Duration(days: 365)), // Allow booking up to 1 year ahead
      selectableDayPredicate: (DateTime date) {
        // Only allow current date and future dates
        return date.isAtSameMomentAs(DateTime.now()) || date.isAfter(DateTime.now().subtract(Duration(days: 1)));
      },
    );

    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        // Reset slot selections when date changes
        selectedDaySlotId = null;
        selectedSlotTimeId = null;
        selectedSlotSplitTimeId = null;
        selectedStartTime = null;
        selectedEndTime = null;
        doctorSlotsResponse = null;
      });

      print("Selected appointment date: ${DateFormat('yyyy-MM-dd').format(selectedDate)}");

      // Load slots for the selected date if doctor is already selected
      if (_selectedDoctor != null) {
        await _loadDoctorSlots();
      } else {
        _showSnackBar('Please select a doctor first to view available slots');
      }
    }
  }


  // Submit form and register patient
  Future<void> _submitForm() async {
    if (!_validateForm()) {
      return;
    }
    if (_selectedDoctor == null) {
      _showSnackBar('Please select a doctor');
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      final selectedDoctorId = _selectedDoctor!.id;

      // Prepare form data
      Map<String, dynamic> patientData = {
        // Personal Information
        'patientName': _fullNameController.text.trim(),
        'dob': _dobBackendFormat ?? '',
        'age': _ageController.text.trim(),
        'gender': _selectedGender,
        'mobileNumber': _phoneController.text.trim(),
        'emailId': _emailController.text.trim(),
        'address': _addressController.text.trim(),
        'currentAddress': _currentAddressController.text.trim(),
        'emergencyContact': _emergencyContactController.text.trim(),
        'emergencyName': _emergencyNameController.text.trim(),
        'relationshipType': _selectedRelationshipType,
        // Medical Information
        'policyNumber': _policyNumberController.text.trim(),
        'disability': _hasDisability.toString(),
        // Appointment Details
        'hospitalId': await _getHospitalId(),
        'doctorId': selectedDoctorId,
        'appointmentDate': DateFormat('yyyy-MM-dd').format(selectedDate),
        'daySlotId': selectedDaySlotId.toString(),
        'timeSlotId': selectedSlotTimeId.toString(),
        'doctorSlotSplitTimeId': selectedSlotSplitTimeId.toString(),
        'slotStartTime': selectedStartTime,
        'slotEndTime': selectedEndTime,
        'slotTime': '15 mins',
        'patientNotes': _patientNotesController.text.trim(),
        'appointmentType': "ONLINE",
        // Additional fields
        'bloodGroup': widget.formData?["bloodGroup"] ?? '',
        'previousMedicalHistory': widget.formData?["previousMedicalHistory"] ?? '',
        'insuranceDetails': widget.formData?["insuranceDetails"] ?? '',
        'insurerName': widget.formData?["insurerName"] ?? '',
        'insuranceProvider': widget.formData?["insuranceProvider"] ?? '',
      };

      // Handle file uploads based on platform
      List<MultipartFile> documentFiles = [];
      if (uploadedFiles.isNotEmpty) {
        for (var file in uploadedFiles) {
          try {
            if (kIsWeb) {
              if (file.bytes != null) {
                documentFiles.add(MultipartFile.fromBytes(
                  file.bytes!,
                  filename: file.name,
                ));
              }
            } else {
              if (file.path != null) {
                documentFiles.add(await MultipartFile.fromFile(
                  file.path!,
                  filename: file.name,
                ));
              }
            }
          } catch (fileError) {
            print('Error processing file ${file.name}: $fileError');
          }
        }
      }

      print("Submitting appointment for doctor ID: $selectedDoctorId");
      print("Appointment data: ${patientData.toString()}");

      // Call the API
      final result = await registerPatientAsForm(patientData);

      setState(() {
        isSubmitting = false;
      });

      if (result['success']) {
        _showSnackBar('Appointment booked successfully!');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => WelcomeScreen()),
        );
      } else {
        // Show the specific error message from the API
        String errorMessage = result['message'] ?? 'Failed to book appointment';
        _showSnackBar(errorMessage);

        // Optionally log the full error for debugging
        print('API Error Details: ${result['errorDetails']}');
        print('Status Code: ${result['statusCode']}');
      }

    } catch (e) {
      setState(() {
        isSubmitting = false;
      });
      print('Error submitting form: $e');
      _showSnackBar('An error occurred while booking appointment: ${e.toString()}');
    }
  }

  Future<int?> _getHospitalId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('hospital_id');
  }




  Future<List<MultipartFile>> prepareFileUploads(List<String> filePaths) async {
    List<MultipartFile> multipartFiles = [];
    for (String path in filePaths) {
      try {
        MultipartFile file = await MultipartFile.fromFile(path);
        multipartFiles.add(file);
      } catch (e) {
        print('Error preparing file for upload: $e');
      }
    }
    return multipartFiles;
  }


  void _validateAndUpdateUI() {
    setState(() {
      // Force rebuild of form fields
      _formKey.currentState?.validate();
    });
  }

  @override
  Widget build(BuildContext context) {
    List<DaySlot> matchingDaySlots = getMatchingDaySlots();
    return Scaffold(
      appBar:
      AppBar(
        elevation: 0,
        backgroundColor: colors.whitecolor,
        leading: PopupMenuButton<String>(
          icon: Icon(Icons.menu, color: Colors.black), // Hamburger icon
          onSelected: (value) {
            if (value == 'logout') {
              // Handle logout here
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()),
              );
            }
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
            const PopupMenuItem<String>(
              value: 'logout',
              child: Text('Logout'),
            ),
          ],
        ),
        title: const Text(
          "Medical Appointment",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.camera_alt, color: Colors.black),
            tooltip: "Scan documents",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => HomeScreen()),
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Theme.of(context).primaryColor.withOpacity(0.05), Colors.white],
          ),
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ///////////////////////////////PI////////////////////////////////////
                _buildSectionHeader("Personal Information", Icons.person),
                Card(
                  elevation: 2,
                  margin: EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildFormField(
                          "Full Name",
                          _fullNameController,
                          focusNode: _fullNameFocus,
                          errorKey: 'fullName',
                        ),
                        SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _buildFormField(
                                "Date of Birth",
                                _dobController,
                                readOnly: true,
                                onTap: () => _selectDateOfBirth(context),
                                suffix: Icon(Icons.calendar_today, size: 20),
                              ),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: _buildDropdown(
                                "Relationship",
                                ["Self", "Spouse", "Child"],
                                _selectedRelationshipType,
                                    (value) {
                                  setState(() {
                                    _selectedRelationshipType = value;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child:_buildFormField(
                                "Age",
                                _ageController,
                                keyboardType: TextInputType.number,
                                readOnly: true,
                              ),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: _buildDropdown(
                                "Gender",
                                ["Male", "Female", "Other"],
                                _selectedGender,
                                    (value) {
                                  setState(() {
                                    _selectedGender = value;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _buildFormField(
                                "Phone Number",
                                _phoneController,
                                prefix: Icon(Icons.phone, size: 20),
                                keyboardType: TextInputType.number,
                                focusNode: _phoneFocus,
                                errorKey: 'phone',
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(10),
                                ],
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter emergency contact number';
                                  } else if (value.length != 10) {
                                    return 'Emergency contact must be 10 digits';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: _buildFormField(
                                "Email ID",
                                _emailController,
                                keyboardType: TextInputType.emailAddress,
                                prefix: Icon(Icons.email, size: 20),
                                focusNode: _emailFocus,
                                errorKey: 'email',

                              ),

                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        _buildFormField(
                          "Permanent Address",
                          _addressController,
                          prefix: Icon(Icons.home, size: 20),
                          maxLines: 2,
                        ),
                        SizedBox(height: 16),
                        _buildFormField(
                          "Current Address",
                          _currentAddressController,
                          prefix: Icon(Icons.location_on, size: 20),
                          hint: "If different from permanent address",
                          maxLines: 2,
                        ),
                        SizedBox(height: 16),
                        _buildFormField(
                          "Emergency Contact",
                          _emergencyContactController,
                          prefix: Icon(Icons.contact_phone, size: 20),
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(10),
                          ],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter emergency contact number';
                            } else if (value.length != 10) {
                              return 'Emergency contact must be 10 digits';
                            }
                            return null;
                          },
                        ),

                      ],
                    ),
                  ),
                ),
                /////////////////////////////  MI   //////////////////////////////////
                _buildSectionHeader("Medical Information", Icons.medical_services),
                Card(
                  elevation: 2,
                  margin: EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDoctorDropdown(), // Replaces the static _buildDropdown
                        SizedBox(height: 16),
                        _buildFormField(
                          "Emergency Contact Name",
                          _emergencyNameController,
                          prefix: Icon(Icons.person, size: 20),
                        ),
                        SizedBox(height: 16),
                        _buildFormField(
                          "Insurance Policy Number",
                          _policyNumberController,
                          prefix: Icon(Icons.policy, size: 20),
                        ),
                        SizedBox(height: 16),
                        InkWell(
                          onTap: () {
                            setState(() {
                              _hasDisability = !_hasDisability;
                            });
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: Checkbox(
                                    value: _hasDisability,
                                    onChanged: (val) {
                                      setState(() {
                                        _hasDisability = val ?? false;
                                      });
                                    },
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                  ),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  "Person with disability",
                                  style: TextStyle(fontSize: 16),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // _buildAppointmentDateTimeSection("Appointment Date & Time", Icons.calendar_month),
                // Card(
                //   elevation: 2,
                //   margin: EdgeInsets.only(bottom: 16),
                //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                //   child: Padding(
                //     padding: EdgeInsets.all(16),
                //     child: Column(
                //       crossAxisAlignment: CrossAxisAlignment.start,
                //       children: [
                //         InkWell(
                //           onTap: () => _selectAppointmentDate(context),
                //           borderRadius: BorderRadius.circular(8),
                //           child: Container(
                //             padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                //             decoration: BoxDecoration(
                //               border: Border.all(color: Colors.grey.shade300),
                //               borderRadius: BorderRadius.circular(8),
                //             ),
                //             child: Row(
                //               children: [
                //                 Icon(Icons.calendar_today, color: Theme.of(context).primaryColor),
                //                 SizedBox(width: 12),
                //                 Column(
                //                   crossAxisAlignment: CrossAxisAlignment.start,
                //                   children: [
                //                     Text(
                //                       "Date: ${DateFormat('EEE, MMM d, yyyy').format(selectedDate)}",
                //                       style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                //                     ),
                //                     SizedBox(height: 4),
                //                     Text(
                //                       "Tap to change (Current & Future dates only)",
                //                       style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                //                     ),
                //                   ],
                //                 ),
                //               ],
                //             ),
                //           ),
                //         ),
                //
                //         SizedBox(height: 16),
                //         Text(
                //           "Available Time Slots",
                //           style: TextStyle(
                //             fontSize: 16,
                //             fontWeight: FontWeight.w500,
                //             color: Theme.of(context).primaryColor,
                //           ),
                //         ),
                //         SizedBox(height: 12),
                //
                //         if (isLoadingSlots)
                //           Container(
                //             height: 100,
                //             alignment: Alignment.center,
                //             child: Column(
                //               mainAxisAlignment: MainAxisAlignment.center,
                //               children: [
                //                 CircularProgressIndicator(),
                //                 SizedBox(height: 12),
                //                 Text("Loading available slots..."),
                //               ],
                //             ),
                //           )
                //         else if (matchingDaySlots.isEmpty && selectedDoctorId != null)
                //           Container(
                //             padding: EdgeInsets.all(16),
                //             decoration: BoxDecoration(
                //               color: Colors.orange.shade50,
                //               borderRadius: BorderRadius.circular(8),
                //             ),
                //             child: Row(
                //               children: [
                //                 Icon(Icons.info_outline, color: Colors.orange),
                //                 SizedBox(width: 12),
                //                 Expanded(
                //                   child: Text(
                //                     "No slots available for ${DateFormat('EEEE').format(selectedDate)}. Please select another date.",
                //                     style: TextStyle(
                //                       color: Colors.orange.shade800,
                //                     ),
                //                   ),
                //                 ),
                //               ],
                //             ),
                //           )
                //         else
                //           ListView.builder(
                //             shrinkWrap: true,
                //             physics: NeverScrollableScrollPhysics(),
                //             itemCount: matchingDaySlots.length,
                //             itemBuilder: (context, dayIndex) {
                //               final daySlot = matchingDaySlots[dayIndex];
                //               return Column(
                //                 crossAxisAlignment: CrossAxisAlignment.start,
                //                 children: daySlot.slotTimes.map((slotTime) {
                //                   return Column(
                //                     crossAxisAlignment: CrossAxisAlignment.start,
                //                     children: [
                //                       Padding(
                //                         padding: EdgeInsets.symmetric(vertical: 8),
                //                         child: Row(
                //                           children: [
                //                             Icon(Icons.access_time, size: 18, color: Colors.grey.shade600),
                //                             SizedBox(width: 8),
                //                             Text(
                //                               "${slotTime.startTime} - ${slotTime.endTime}",
                //                               style: TextStyle(
                //                                 fontWeight: FontWeight.w500,
                //                                 color: Colors.grey.shade700,
                //                               ),
                //                             ),
                //                           ],
                //                         ),
                //                       ),
                //                       Container(
                //                         margin: EdgeInsets.only(bottom: 16),
                //                         child: Wrap(
                //                           spacing: 8,
                //                           runSpacing: 8,
                //                           children: slotTime.slotSplitTimes.map((splitTime) {
                //                             bool isSelected = selectedSlotSplitTimeId == splitTime.slotSplitTimeId;
                //                             bool isAvailable = splitTime.isAvailable;
                //
                //                             return InkWell(
                //                               onTap: isAvailable ? () {
                //                                 setState(() {
                //                                   selectedDaySlotId = daySlot.daySlotId;
                //                                   selectedSlotTimeId = slotTime.slotTimeId;
                //                                   selectedSlotSplitTimeId = splitTime.slotSplitTimeId;
                //                                   selectedStartTime = splitTime.slotStartTime;
                //                                   selectedEndTime = splitTime.slotEndTime;
                //                                 });
                //                               } : null,
                //                               borderRadius: BorderRadius.circular(8),
                //                               child: Container(
                //                                 padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                //                                 decoration: BoxDecoration(
                //                                   color: isSelected
                //                                       ? Theme.of(context).primaryColor.withOpacity(0.15)
                //                                       : isAvailable
                //                                       ? Colors.green.shade50
                //                                       : Colors.red.shade50,
                //                                   borderRadius: BorderRadius.circular(8),
                //                                   border: Border.all(
                //                                     color: isSelected
                //                                         ? Theme.of(context).primaryColor
                //                                         : isAvailable
                //                                         ? Colors.green.shade300
                //                                         : Colors.red.shade300,
                //                                   ),
                //                                 ),
                //                                 child: Column(
                //                                   children: [
                //                                     Text(
                //                                       splitTime.getTimeRange(),
                //                                       style: TextStyle(
                //                                         color: isSelected
                //                                             ? Theme.of(context).primaryColor
                //                                             : isAvailable
                //                                             ? Colors.green.shade700
                //                                             : Colors.red.shade700,
                //                                         fontWeight: FontWeight.w600,
                //                                       ),
                //                                     ),
                //                                     SizedBox(height: 4),
                //                                     Container(
                //                                       padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                //                                       decoration: BoxDecoration(
                //                                         color: isSelected
                //                                             ? Theme.of(context).primaryColor.withOpacity(0.1)
                //                                             : isAvailable
                //                                             ? Colors.green.shade100
                //                                             : Colors.red.shade100,
                //                                         borderRadius: BorderRadius.circular(4),
                //                                       ),
                //                                       child: Text(
                //                                         splitTime.slotStatus,
                //                                         style: TextStyle(
                //                                           fontSize: 12,
                //                                           color: isSelected
                //                                               ? Theme.of(context).primaryColor
                //                                               : isAvailable
                //                                               ? Colors.green.shade700
                //                                               : Colors.red.shade700,
                //                                         ),
                //                                       ),
                //                                     ),
                //                                   ],
                //                                 ),
                //                               ),
                //                             );
                //                           }).toList(),
                //                         ),
                //                       ),
                //                     ],
                //                   );
                //                 }).toList(),
                //               );
                //             },
                //           ),
                //       ],
                //     ),
                //   ),
                // ),

                _buildAppointmentDateTimeSection("Appointment Date & Time", Icons.calendar_month),

                _buildSectionHeader("Additional Details", Icons.description),
                Card(
                  elevation: 2,
                  margin: EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFormField(
                          "Patient Notes",
                          _patientNotesController,
                          maxLines: 3,
                          hint: "Describe your symptoms or reason for visit",
                        ),
                        SizedBox(height: 16),
                        Text(
                          "Medical Records & Documents",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        SizedBox(height: 12),
                        InkWell(
                          onTap: () async {
                            FilePickerResult? result = await FilePicker.platform.pickFiles(allowMultiple: true);

                            if (result != null) {
                              setState(() {
                                uploadedFiles.addAll(result.files);
                              });
                            }
                          },


                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(8),
                              color: Colors.grey.shade50,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.cloud_upload, color: Theme.of(context).primaryColor),
                                SizedBox(width: 8),
                                Text(
                                  "Upload Documents",
                                  style: TextStyle(
                                    color: Theme.of(context).primaryColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (uploadedFiles.isNotEmpty)
                          Padding(
                            padding: EdgeInsets.only(top: 16),
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "${uploadedFiles.length} file(s) selected",
                                    style: TextStyle(fontWeight: FontWeight.w500),
                                  ),
                                  SizedBox(height: 8),
                                  ...uploadedFiles.asMap().entries.map((entry) {
                                    int index = entry.key;
                                    PlatformFile file = entry.value;

                                    return Padding(
                                      padding: EdgeInsets.only(bottom: 8),
                                      child: Row(
                                        children: [
                                          Icon(Icons.insert_drive_file, size: 16, color: Colors.grey),
                                          SizedBox(width: 8),
                                          Expanded(child: Text(file.name)),
                                          IconButton(
                                            icon: Icon(Icons.close, size: 16),
                                            padding: EdgeInsets.zero,
                                            constraints: BoxConstraints(),
                                            onPressed: () {
                                              setState(() {
                                                uploadedFiles.removeAt(index);
                                              });
                                            },
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),

                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 24),
                Center(
                  child:
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 3,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                    onPressed: isSubmitting
                        ? null
                        : (selectedSlotSplitTimeId != null ? _submitForm : null),
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.5,
                      child: Center(
                        child: isSubmitting
                            ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(color: Colors.white),
                            ),
                            SizedBox(width: 12),
                            Text("Processing..."),
                          ],
                        )
                            : Text(
                          "Book Appointment",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

// Helper methods for UI components
  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueGrey.shade700),
          SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blueGrey.shade700,
            ),
          ),
        ],
      ),
    );
  }



  Widget _buildFormField(
      String label,
      TextEditingController controller, {
        String? hint,
        int maxLines = 1,
        TextInputType keyboardType = TextInputType.text,
        Function(String)? onChanged,
        Widget? suffix,
        Widget? prefix,
        bool readOnly = false,
        VoidCallback? onTap,
        List<TextInputFormatter>? inputFormatters,
        String? Function(String?)? validator,
        FocusNode? focusNode,
        String? errorKey,
        IconData? prefixIconData,
      }) {
    bool hasError = errorKey != null && (_fieldErrors[errorKey] == true);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          key: ValueKey('${label}_${controller.hashCode}'), // Add unique key
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          readOnly: readOnly,
          onTap: onTap,
          inputFormatters: inputFormatters,
          validator: validator,
          focusNode: focusNode,
          onChanged: (value) {
            // Clear error when user starts typing
            if (hasError && value.isNotEmpty) {
              setState(() {
                _fieldErrors[errorKey!] = false;
              });
            }
            // Call custom onChanged if provided
            if (onChanged != null) {
              onChanged(value);
            }
          },
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            prefixIcon: prefixIconData != null
                ? Icon(prefixIconData, size: 20)
                : prefix,
            suffixIcon: suffix,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: hasError ? Colors.red : Colors.grey.shade300,
                width: hasError ? 2 : 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: hasError ? Colors.red : Theme.of(context).primaryColor,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.red, width: 2),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.red, width: 2),
            ),
            filled: true,
            fillColor: hasError ? Colors.red.shade50 : Colors.grey.shade50,
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            // Ensure label is always visible
            floatingLabelBehavior: FloatingLabelBehavior.auto,
          ),
        ),
        if (hasError)
          Padding(
            padding: EdgeInsets.only(top: 4, left: 12),
            child: Text(
              _getFieldErrorMessage(errorKey!),
              style: TextStyle(
                color: Colors.red,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }


  Widget _buildAppointmentDateTimeSection(String title, IconData icon) {
    List<DaySlot> matchingDaySlots = getMatchingDaySlots();

    return Card(
      elevation: 2,
      margin: EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date Selection
            InkWell(
              onTap: () => _selectAppointmentDate(context),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, color: Theme.of(context).primaryColor),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Appointment Date",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            DateFormat('EEE, MMM d, yyyy').format(selectedDate),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.edit, color: Colors.grey.shade500, size: 20),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // Available Time Slots Header
            Row(
              children: [
                Icon(Icons.access_time, color: Theme.of(context).primaryColor, size: 20),
                SizedBox(width: 8),
                Text(
                  "Available Time Slots",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                if (matchingDaySlots.isNotEmpty && !isLoadingSlots)
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "${_getTotalAvailableSlots(matchingDaySlots)} available",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 12),

            // Loading State
            if (isLoadingSlots)
              Container(
                height: 120,
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text(
                      "Loading available slots for ${DateFormat('MMM d').format(selectedDate)}...",
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              )

            // No Doctor Selected
            else if (_selectedDoctor == null)
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue.shade600),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "Please select a doctor first to view available time slots.",
                        style: TextStyle(
                          color: Colors.blue.shade800,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              )

            // No Slots Available
            else if (matchingDaySlots.isEmpty && _selectedDoctor != null)
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(Icons.event_busy, color: Colors.orange.shade600),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              "No slots available for Dr. ${_selectedDoctor!.firstname} ${_selectedDoctor!.lastName}",
                              style: TextStyle(
                                color: Colors.orange.shade800,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        "on ${DateFormat('EEEE, MMM d, yyyy').format(selectedDate)}",
                        style: TextStyle(
                          color: Colors.orange.shade700,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () => _selectAppointmentDate(context),
                        icon: Icon(Icons.calendar_today, size: 16),
                        label: Text("Try Another Date"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange.shade100,
                          foregroundColor: Colors.orange.shade700,
                          elevation: 0,
                        ),
                      ),
                    ],
                  ),
                )

              // Available Slots
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: matchingDaySlots.length,
                  itemBuilder: (context, dayIndex) {
                    final daySlot = matchingDaySlots[dayIndex];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: daySlot.slotTimes.map((slotTime) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Time Range Header
                            Container(
                              margin: EdgeInsets.symmetric(vertical: 8),
                              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.schedule, size: 16, color: Colors.grey.shade600),
                                  SizedBox(width: 6),
                                  Text(
                                    "${slotTime.startTime} - ${slotTime.endTime}",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade700,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Individual Time Slots
                            Container(
                              margin: EdgeInsets.only(bottom: 16),
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: slotTime.slotSplitTimes.map((splitTime) {
                                  bool isSelected = selectedSlotSplitTimeId == splitTime.slotSplitTimeId;
                                  bool isAvailable = splitTime.isAvailable;

                                  return InkWell(
                                    onTap: isAvailable ? () {
                                      setState(() {
                                        selectedDaySlotId = daySlot.daySlotId;
                                        selectedSlotTimeId = slotTime.slotTimeId;
                                        selectedSlotSplitTimeId = splitTime.slotSplitTimeId;
                                        selectedStartTime = splitTime.slotStartTime;
                                        selectedEndTime = splitTime.slotEndTime;
                                      });
                                      _showSnackBar('Selected ${splitTime.getTimeRange()}');
                                    } : null,
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? Theme.of(context).primaryColor.withOpacity(0.15)
                                            : isAvailable
                                            ? Colors.green.shade50
                                            : Colors.red.shade50,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: isSelected
                                              ? Theme.of(context).primaryColor
                                              : isAvailable
                                              ? Colors.green.shade300
                                              : Colors.red.shade300,
                                          width: isSelected ? 2 : 1,
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          Text(
                                            splitTime.getTimeRange(),
                                            style: TextStyle(
                                              color: isSelected
                                                  ? Theme.of(context).primaryColor
                                                  : isAvailable
                                                  ? Colors.green.shade700
                                                  : Colors.red.shade700,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13,
                                            ),
                                          ),
                                          SizedBox(height: 4),
                                          Container(
                                            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: isSelected
                                                  ? Theme.of(context).primaryColor.withOpacity(0.1)
                                                  : isAvailable
                                                  ? Colors.green.shade100
                                                  : Colors.red.shade100,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              splitTime.slotStatus,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: isSelected
                                                    ? Theme.of(context).primaryColor
                                                    : isAvailable
                                                    ? Colors.green.shade700
                                                    : Colors.red.shade700,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    );
                  },
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown(
      String label,
      List<String> items,
      String? value,
      Function(String?) onChanged, {
        IconData? icon,
        String Function(String)? labelBuilder,
      }) {
    return DropdownButtonFormField<String>(
      key: ValueKey('${label}_dropdown'), // Add unique key
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: icon != null ? Icon(icon, size: 20) : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.blue.shade300, width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      value: items.contains(value) ? value : null, // Ensure value exists in items
      items: items.map((item) => DropdownMenuItem(
        value: item,
        child: Text(
          labelBuilder != null && value != null ? labelBuilder(value) : item,
        ),
      )).toList(),
      onChanged: onChanged,
      isExpanded: true, // Prevent overflow issues
    );
  }



  String _getFieldErrorMessage(String errorKey) {
    switch (errorKey) {
      case 'fullName':
        return 'Full name is required';
      case 'phone':
        return 'Valid 10-digit phone number required';
      case 'email':
        return 'Valid email address required';
      case 'dob':
        return 'Date of birth is required';
      case 'gender':
        return 'Please select gender';
      case 'relationship':
        return 'Please select relationship';
      case 'doctor':
        return 'Please select a doctor';
      case 'emergencyContact':
        return 'Valid emergency contact required';
      default:
        return 'This field is required';
    }
  }

  Widget _buildDoctorDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<Doctor>(
          decoration: InputDecoration(
            labelText: "Select Doctor",
            prefixIcon: Icon(Icons.person_outline, size: 20),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.blue.shade300, width: 2),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          value: _selectedDoctor,
          hint: Text("Choose a doctor"),
          isExpanded: true,
          items: doctors.isEmpty
              ? []
              : doctors.map((doctor) {
            return DropdownMenuItem<Doctor>(
              value: doctor,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Dr. ${doctor.firstname} ${doctor.lastName}",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (doctor.specialties.isNotEmpty)
                    Text(
                      doctor.specialties.take(2).join(', '),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            );
          }).toList(),
          selectedItemBuilder: (BuildContext context) {
            return doctors.map<Widget>((Doctor doctor) {
              return Container(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Dr. ${doctor.firstname} ${doctor.lastName}",
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList();
          },
          onChanged: doctors.isEmpty ? null : (Doctor? selectedDoctor) async {
            setState(() {
              _selectedDoctor = selectedDoctor;
              selectedDoctorId = selectedDoctor?.id.toString();

              // Reset slot selections when doctor changes
              selectedDaySlotId = null;
              selectedSlotTimeId = null;
              selectedSlotSplitTimeId = null;
              selectedStartTime = null;
              selectedEndTime = null;
              doctorSlotsResponse = null;
            });

            print("Selected doctor: ${selectedDoctor?.firstname} ${selectedDoctor?.lastName}");
            print("Selected doctor ID: ${selectedDoctor?.id}");

            // Load slots for the selected doctor and current date
            if (selectedDoctor != null) {
              await _loadDoctorSlots();
            }
          },
          validator: (value) {
            if (value == null) {
              return 'Please select a doctor';
            }
            return null;
          },
        ),

        // Show loading indicator when doctors are being fetched
        if (doctors.isEmpty)
          Padding(
            padding: EdgeInsets.only(top: 8),
            child: Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 8),
                Text(
                  "Loading doctors...",
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }





  void dispose() {
    // Remove listeners before disposing
    _fullNameController.removeListener(() {});
    _phoneController.removeListener(() {});
    _emailController.removeListener(() {});

    // Dispose controllers
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _dobController.dispose();
    _ageController.dispose();
    _addressController.dispose();
    _currentAddressController.dispose();
    _emergencyContactController.dispose();
    _emergencyNameController.dispose();
    _policyNumberController.dispose();
    _patientNotesController.dispose();

    // Dispose focus nodes
    _fullNameFocus.dispose();
    _phoneFocus.dispose();
    _emailFocus.dispose();
    _dobFocus.dispose();

    super.dispose();
  }



}
