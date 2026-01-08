import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:healthcare_app/features/form/presentation/widgets/form_widgets.dart';

import '../bloc/form_bloc.dart';

class formfille extends StatelessWidget {
  const formfille({super.key});

  @override
  Widget build(BuildContext context) {
      return  BlocProvider(
      create: (context) => FormFillBloc(),
      child: FormFillScreen(formData: {}),
    );
  }
}
