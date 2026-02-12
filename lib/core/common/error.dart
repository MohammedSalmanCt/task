import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ErrorCustomWidget extends StatelessWidget {
  final String error;
  const ErrorCustomWidget({super.key,required this.error});

  @override
  Widget build(BuildContext context) {
    return Center(
      child:Text(error,style: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w200,
          color:Colors.black
      ),) ,
    );
  }
}