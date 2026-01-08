import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:healthcare_app/features/core/networks/dio_client.dart';
import 'package:healthcare_app/features/core/networks/token_manager.dart';
import 'package:healthcare_app/features/loginscreen/presentation/screens/loginscreen.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../form/presentation/screens/form_file.dart' hide FormFillScreen;
import '../../form/presentation/widgets/form_widgets.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  File? _imageFile;
  bool _isUploading = false;

  Future<void> _pickImage(ImageSource source) async {
    final permissionStatus = await _handlePermissions(source);
    if (!permissionStatus) return;

    final pickedFile = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1920, // Limit image size for better processing
      maxHeight: 1920,
      imageQuality: 85, // Reduce file size while maintaining quality
    );

    if (pickedFile != null) {
      final file = File(pickedFile.path);

      // Check file size (limit to 5MB)
      final fileSize = await file.length();
      if (fileSize > 5 * 1024 * 1024) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Image is too large (${(fileSize / (1024 * 1024)).toStringAsFixed(1)}MB). Please select a smaller image."),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      setState(() {
        _imageFile = file;
      });
    }
  }

  Future<bool> _handlePermissions(ImageSource source) async {
    if (source == ImageSource.camera) {
      final cameraStatus = await Permission.camera.request();
      return cameraStatus.isGranted;
    } else {
      final photosStatus = await Permission.photos.request(); // iOS
      final storageStatus = await Permission.storage.request(); // Android
      return photosStatus.isGranted || storageStatus.isGranted;
    }
  }

  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: Icon(Icons.photo_library),
              title: Text("Gallery"),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: Icon(Icons.camera_alt),
              title: Text("Camera"),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendImage() async {
    if (!mounted) return;

    if (_imageFile == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Please select an image first.")),
        );
      }
      return;
    }

    setState(() {
      _isUploading = true;
    });

    // Show loading indicator
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // CircularProgressIndicator(),
                // SizedBox(height: 16),
                // Text(
                //   "Processing image...",
                //   style: TextStyle(color: Colors.white),
                // ),
              ],
            ),
          );
        },
      );
    }

    try {
      final dioClient = DioClient();
      String fileName = path.basename(_imageFile!.path);

      // Log file details for debugging
      final fileSize = await _imageFile!.length();
      print("📁 File details:");
      print("   Name: $fileName");
      print("   Size: ${(fileSize / 1024).toStringAsFixed(1)} KB");
      print("   Path: ${_imageFile!.path}");

      FormData formData = FormData.fromMap({
        "files": await MultipartFile.fromFile(
          _imageFile!.path,
          filename: fileName,
          // Explicitly set content type for better server recognition
          contentType: DioMediaType.parse(_getContentType(fileName)),
        ),
      });

      final response = await dioClient.uploadFile(
        '/extract-dynamic-fields/',
        formData,
        onSendProgress: (sent, total) {
          print("📤 Upload progress: ${(sent / total * 100).toStringAsFixed(2)}%");
        },
      );

      // Dismiss loading dialog
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      // Handle response
      if (response.statusCode == 200) {
        print("✅ Upload successful: ${response.statusCode}");
        print("📄 Full response: ${jsonEncode(response.data)}");

        await _handleSuccessfulResponse(response.data);
      } else {
        await _handleErrorResponse(response);
      }

    } catch (e) {
      await _handleException(e);
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  String _getContentType(String fileName) {
    final extension = path.extension(fileName).toLowerCase();
    switch (extension) {
      case '.jpg':
      case '.jpeg':
        return 'image/jpeg';
      case '.png':
        return 'image/png';
      case '.gif':
        return 'image/gif';
      case '.webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }

  Future<void> _handleSuccessfulResponse(dynamic responseData) async {
    try {
      // Validate response structure
      if (responseData == null || responseData is! Map<String, dynamic>) {
        throw Exception("Invalid response format: Response data is null or not a map");
      }

      final results = responseData["results"];
      if (results == null || results is! List || results.isEmpty) {
        throw Exception("Invalid response format: 'results' field is missing, not a list, or empty");
      }

      final firstResult = results[0];
      if (firstResult == null || firstResult is! Map<String, dynamic>) {
        throw Exception("Invalid response format: First result is null or not a map");
      }

      print("📋 Processing result: ${jsonEncode(firstResult)}");

      final status = firstResult["status"];
      final filename = firstResult["filename"] ?? "Unknown file";
      final errorMessage = firstResult["error_message"]; // Check if server provides error details

      if (status == "success") {
        final formFields = firstResult["fields"];

        if (formFields == null || formFields is! Map<String, dynamic>) {
          throw Exception("Invalid response format: 'fields' is null or not a map");
        }

        print("✅ Extracted form fields: ${jsonEncode(formFields)}");

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Form data extracted successfully!"),
              backgroundColor: Colors.green,
            ),
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => FormFillScreen(formData: formFields),
            ),
          );
        }

      } else if (status == "error") {
        // Enhanced error handling with specific suggestions
        String userMessage = _getErrorMessageForUser(filename, errorMessage);

        print("❌ File processing failed for: $filename");
        print("❌ Status: $status");
        if (errorMessage != null) {
          print("❌ Server error message: $errorMessage");
        }

        if (mounted) {
          _showErrorDialog(
            title: "Image Processing Failed",
            message: userMessage,
            suggestions: _getImageQualityTips(),
          );
        }

      } else {
        throw Exception("Unknown status: $status for file: $filename");
      }

    } catch (parseError) {
      print("❌ Error parsing response: $parseError");
      print("❌ Full response data: $responseData");

      if (mounted) {
        _showErrorDialog(
          title: "Processing Error",
          message: "Failed to process the server response. Please try again.",
          suggestions: ["Check your internet connection", "Try with a different image"],
        );
      }
    }
  }

  String _getErrorMessageForUser(String filename, dynamic errorMessage) {
    String baseMessage = "Could not extract data from the image.";

    if (errorMessage != null) {
      // If server provides specific error message, use it
      return "$baseMessage\n\nServer message: $errorMessage";
    }

    // Provide generic suggestions based on file type
    final extension = path.extension(filename).toLowerCase();
    switch (extension) {
      case '.jpg':
      case '.jpeg':
        return "$baseMessage\n\nTip: Ensure the image is clear and contains readable text or forms.";
      case '.png':
        return "$baseMessage\n\nTip: Try using a JPEG format or ensure the image has good contrast.";
      default:
        return "$baseMessage\n\nTip: Try using a JPEG or PNG format with clear, readable content.";
    }
  }

  List<String> _getImageQualityTips() {
    return [
      "• Ensure good lighting when taking the photo",
      "• Keep the camera steady to avoid blur",
      "• Make sure text is clearly visible",
      "• Avoid shadows or glare on the document",
      "• Take the photo straight-on (not at an angle)",
      "• Use a higher resolution if possible"
    ];
  }

  void _showErrorDialog({
    required String title,
    required String message,
    required List<String> suggestions,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(message),
                if (suggestions.isNotEmpty) ...[
                  SizedBox(height: 16),
                  Text(
                    "Tips for better results:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  ...suggestions.map((tip) => Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Text(tip, style: TextStyle(fontSize: 14)),
                  )),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              child: Text("Try Again"),
              onPressed: () {
                Navigator.of(context).pop();
                _showPickerOptions();
              },
            ),
            TextButton(
              child: Text("OK"),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleErrorResponse(Response response) async {
    print("❌ Upload failed with status: ${response.statusCode}");
    print("📄 Error response data: ${response.data}");

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Upload failed: ${response.statusMessage ?? 'Unknown error'}"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _handleException(dynamic e) async {
    // Dismiss loading dialog if it's showing
    if (mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }

    if (e is DioException) {
      print("❌ Dio error: ${e.response?.statusCode}");
      print("📄 Error response data: ${e.response?.data}");

      if (e.response?.statusCode == 401) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Session expired. Please login again.")),
          );

          Future.delayed(Duration(seconds: 2), () {
            if (mounted) {
              TokenManager().clearTokens();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => LoginScreen()),
                    (route) => false,
              );
            }
          });
        }
      } else if (e.response?.statusCode == 413) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Image file is too large. Please select a smaller image."),
              backgroundColor: Colors.orange,
            ),
          );
        }
      } else if (e.response?.statusCode == 422) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Invalid image format. Please select a valid image file."),
              backgroundColor: Colors.orange,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Network error. Please check your connection and try again."),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } else {
      print("❌ Unexpected error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("An unexpected error occurred. Please try again."),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Home")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: _isUploading ? null : _showPickerOptions,
              child: _imageFile == null
                  ? Container(
                width: 300,
                height: 400,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[400]!, width: 2, style: BorderStyle.solid),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.camera_alt,
                      size: 100,
                      color: Colors.black54,
                    ),
                    SizedBox(height: 16),
                    Text(
                      "Tap to select image",
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              )
                  : Container(
                width: 300,
                height: 400,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    _imageFile!,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isUploading ? null : _sendImage,
              style: ElevatedButton.styleFrom(
                backgroundColor: _isUploading ? Colors.grey : Color(0xff02576D),
                padding: EdgeInsets.symmetric(vertical: 10, horizontal: 40),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: _isUploading
                  ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  SizedBox(width: 8),
                  Text(
                    "Processing...",
                    style: TextStyle(fontSize: 20, color: Colors.white),
                  ),
                ],
              )
                  : Text(
                "Scan",
                style: TextStyle(fontSize: 20, color: Colors.white),
              ),
            ),
            if (_imageFile != null) ...[
              SizedBox(height: 10),
              TextButton(
                onPressed: _isUploading ? null : () {
                  setState(() {
                    _imageFile = null;
                  });
                },
                child: Text("Clear Image"),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
