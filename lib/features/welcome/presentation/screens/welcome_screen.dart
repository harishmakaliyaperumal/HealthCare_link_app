import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/colors.dart';
import '../../../verifyphonescreen/data/repository/phone_repository_impl.dart';
import '../../../verifyphonescreen/presentation/bloc/verify_bloc.dart';
import '../../../verifyphonescreen/presentation/bloc/verify_event.dart';
import '../../../verifyphonescreen/presentation/screens/phone_no_form.dart';
import '../bloc/welcome_bloc.dart';
import '../bloc/welcome_event.dart';
import '../bloc/welcome_state.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with WidgetsBindingObserver {
  static final AppColors colors = AppColors();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    BlocProvider.of<WelcomeBloc>(context).add(InitWelcomeEvent());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      BlocProvider.of<WelcomeBloc>(context).add(WelcomeReloadedEvent());
    }
  }

  @override
  Widget build(BuildContext context) {

    return BlocBuilder<WelcomeBloc, WelcomeState>(
        builder: (context, state)
    {
      if (state is WelcomeInitial) {
        return const Center(child: CircularProgressIndicator());
      } else if (state is WelcomeLoaded) {
        return Scaffold(

          body: SafeArea(
            child: RepaintBoundary(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery
                        .of(context)
                        .size
                        .height -
                        MediaQuery
                            .of(context)
                            .padding
                            .top,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Logo in center with proper constraints
                        Center(
                          child: Container(
                            width: 150,
                            height: 150,
                            child: Image.asset(
                              'assets/images/logo.png',
                              width: 150,
                              height: 150,
                              fit: BoxFit.contain,
                              // Add error handling for image loading
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 150,
                                  height: 150,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.circular(75),
                                  ),
                                  child: const Icon(
                                    Icons.image_not_supported,
                                    size: 50,
                                    color: Colors.grey,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 50),

                        // Fixed button with improved text rendering
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 32),
                          child: RepaintBoundary(
                            child: SizedBox(
                              width: double.infinity,
                              child: Material(
                                elevation: 5,
                                shadowColor: colors.button_background_color
                                    .withOpacity(0.4),
                                borderRadius: BorderRadius.circular(27),
                                child: InkWell(
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => BlocProvider(
                                          create: (_) => PhoneFormBloc(PhoneFormRepository(Dio())),
                                          child: const PhoneFormScreen(),
                                        ),
                                      ),
                                    );
                                  },


                                  borderRadius: BorderRadius.circular(27),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 16,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.button_background_color,
                                      borderRadius: BorderRadius.circular(
                                          27),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment
                                          .center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // Use DefaultTextStyle to ensure consistent rendering
                                        DefaultTextStyle(
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                            decoration: TextDecoration.none,
                                            fontFamily: null, // Use system default
                                          ),
                                          child: const Text(
                                            'Swipe to Register',
                                            textAlign: TextAlign.center,
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 1,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        const Icon(
                                          Icons.arrow_forward,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Add some bottom padding to prevent layout issues
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }


      return const SizedBox();
        }

    );
  }

}