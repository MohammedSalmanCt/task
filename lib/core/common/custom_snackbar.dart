import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomSnackBar {
  static void show(
      BuildContext context, {
        required String message,
        Color backgroundColor = const Color(0xFF1AE0ED),
        Color textColor = Colors.black87,
        IconData? icon,
        int durationInSeconds = 3,
      }) {
    final snackBar = SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
      duration: Duration(seconds: durationInSeconds),
      content: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: textColor, size: 22),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Center(
                child: Text(
                  message,
                  style: GoogleFonts.inter(
                    color: textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }
  static void error (BuildContext context,{required String message}){
 return CustomSnackBar.show(context, message: message,backgroundColor: Colors.red,
   icon: Icons.error,);
   }
   static void success (BuildContext context,{required String message}){
 return CustomSnackBar.show(context, message: message,backgroundColor: Color.fromRGBO(26, 224, 237, 1),
   icon: Icons.done,);
   }
}
