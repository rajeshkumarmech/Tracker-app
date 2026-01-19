
import 'package:eventbooking/Core/Theme/texttheme.dart';
import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final double height;
  final double width;
  final Color backgroundColor;
  final Color textColor;
  final double fontSize;
  final FontWeight fontWeight;
  final double borderRadius;
  final FontType fontType; // Assuming this is a custom enum used in your app

  const CustomButton({
    super.key,
    required this.text,
    required this.onTap,
    required this.height,
    required this.width,
    this.backgroundColor = const Color.fromARGB(255, 220, 158, 65),
    this.textColor = Colors.white,
    this.fontSize = 20,
    this.fontWeight = FontWeight.w500,
    this.borderRadius = 10,
    required this.fontType,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: Center(
          child: SupportText(
            text: text,
            fontSize: fontSize,
            fontWeight: fontWeight,
            color: textColor,
            fontType: fontType,
          ),
        ),
      ),
    );
  }
}
