import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SafeText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const SafeText(
      this.text, {
        Key? key,
        this.style,
        this.textAlign,
        this.maxLines,
        this.overflow,
      }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Text(
        text,
        style: style?.copyWith(
          // Force specific text rendering properties
          fontFeatures: const [FontFeature.disable('liga')],
          textBaseline: TextBaseline.alphabetic,
        ) ?? const TextStyle(
          fontFeatures: [FontFeature.disable('liga')],
          textBaseline: TextBaseline.alphabetic,
        ),
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
        // Force software rendering for problematic text
        softWrap: true,
        textWidthBasis: TextWidthBasis.longestLine,
      ),
    );
  }
}

class SafeTextFormField extends StatelessWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final InputDecoration? decoration;
  final TextStyle? style;
  final Function(String)? onFieldSubmitted;
  final int? maxLength;

  const SafeTextFormField({
    Key? key,
    this.controller,
    this.focusNode,
    this.keyboardType,
    this.inputFormatters,
    this.decoration,
    this.style,
    this.onFieldSubmitted,
    this.maxLength,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        maxLength: maxLength,
        style: style?.copyWith(
          // Force specific text rendering properties
          fontFeatures: const [FontFeature.disable('liga')],
          textBaseline: TextBaseline.alphabetic,
        ) ?? const TextStyle(
          fontFeatures: [FontFeature.disable('liga')],
          textBaseline: TextBaseline.alphabetic,
        ),
        decoration: decoration,
        onFieldSubmitted: onFieldSubmitted,
        // Enhanced text rendering properties
        textAlign: TextAlign.start,
        textDirection: TextDirection.ltr,
        enableSuggestions: false,
        autocorrect: false,
        textInputAction: TextInputAction.done,
      ),
    );
  }
}