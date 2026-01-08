import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../form/presentation/widgets/form_widgets.dart';
import '../../../welcome/presentation/screens/welcome_screen.dart';
import '../../data/repository/phone_repository_impl.dart';
import '../bloc/verify_bloc.dart';
import '../bloc/verify_event.dart';
import '../bloc/verify_state.dart';

class PhoneFormScreen extends StatefulWidget {
  const PhoneFormScreen({super.key});

  @override
  State<PhoneFormScreen> createState() => _PhoneFormScreenState();
}

class _PhoneFormScreenState extends State<PhoneFormScreen> with WidgetsBindingObserver {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  final _formKey = GlobalKey<FormState>();


  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    WidgetsBinding.instance.addObserver(this);
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      BlocProvider.of<PhoneFormBloc>(context).add(PhoneFormReloadedEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    // Use theme-based text style instead of hardcoded colors
    final textStyle = Theme.of(context).textTheme.bodyLarge?.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      fontFamily: 'Roboto', // Explicitly specify font family
    ) ?? const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      fontFamily: 'Roboto',
    );

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        key: _formKey,
        child: GestureDetector(
          onTap: (){},
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: BlocConsumer<PhoneFormBloc, PhoneFormState>(
                listener: (context, state) {
                  if (state is PhoneFormFailure) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(state.message)),
                    );
                  } else if (state is PhoneFormSuccess) {
                    if (state.statusCode == 0) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FormFillScreen(formData: {
                            "contact_number": _controller.text,
                          }),
                        ),
                      );
                    } else {
                      final title = state.statusCode == 1
                          ? 'Patient Already Registered With Other Hospital'
                          : 'Patient Already Registered With This Hospital';
                      final message = state.statusCode == 1
                          ? 'This phone number is registered with another hospital. Continue to the welcome page?'
                          : 'This phone number is already registered with this hospital. Continue to the welcome page?';

                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (dialogContext) => AlertDialog(
                          title: Text(title),
                          content: Text(message),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(dialogContext),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(dialogContext);
                                Navigator.pushAndRemoveUntil(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const WelcomeScreen(),
                                  ),
                                      (_) => false,
                                );
                              },
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      );
                    }
                  }
                },
                builder: (context, state) {
                  final isLoading = state is PhoneFormLoading;

                  return ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: MediaQuery.of(context).size.height * 0.6,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextFormField(
                          style: GoogleFonts.roboto(),
                          controller: _controller,
                          focusNode: _focusNode,
                          keyboardType: TextInputType.number,
                          maxLength: 10,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) {
                            if (!isLoading && _controller.text.isNotEmpty) {
                              context.read<PhoneFormBloc>().add(
                                VerifyPhoneNumber(_controller.text),
                              );
                            }
                          },
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Phone Number',
                            hintText: 'Enter 10-digit number',
                            counterText: '',
                            prefixIcon: Icon(Icons.phone),
                            border: OutlineInputBorder(),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.blue, width: 2),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter a phone number';
                            }
                            if (value.length != 10) {
                              return 'Phone number must be 10 digits';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: isLoading
                                ? null
                                : () {
                              if (_controller.text.length == 10) {
                                context.read<PhoneFormBloc>().add(
                                  VerifyPhoneNumber(_controller.text),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Please enter a valid 10-digit phone number'),
                                  ),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: isLoading
                                ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                                : Text(
                              'Verify',
                              style: GoogleFonts.roboto(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Enter your 10-digit mobile number to verify',
                          style: textStyle.copyWith(fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}