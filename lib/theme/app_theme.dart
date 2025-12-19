import 'package:flutter/material.dart';
import 'package:go_transitions/go_transitions.dart';

final ThemeData appThemeData = ThemeData(
    pageTransitionsTheme: PageTransitionsTheme(builders: {
      TargetPlatform.android: GoTransitions.fadeUpwards,
      TargetPlatform.iOS: GoTransitions.cupertino,
    }),
    fontFamily: "Inter",
    scaffoldBackgroundColor: const Color(0xFFF5F5F5),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: Colors.deepPurple.shade600,
      foregroundColor: Colors.white,
      elevation: 0,
      highlightElevation: 0,
      focusElevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),
    ),
    appBarTheme: const AppBarTheme(
      // titleTextStyle: TextStyle(
      //   fontSize: 20,
      //   color: Colors.black,
      //   fontWeight: FontWeight.w400,
      // ),
      backgroundColor: Colors.white,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        fixedSize: const Size(double.maxFinite, 50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: _inputBorderStyle(),
      enabledBorder: _inputBorderStyle(),
      focusedBorder: _inputBorderStyle(borderColor: Colors.deepPurple.shade500),
      errorBorder: _inputBorderStyle(borderColor: Colors.red),
      focusedErrorBorder: _inputBorderStyle(borderColor: Colors.red),
      hintStyle: TextStyle(
        fontWeight: FontWeight.w300,
        color: Colors.grey.shade500,
      ),
      labelStyle: TextStyle(
        fontWeight: FontWeight.w300,
        color: Colors.grey.shade500,
      ),
      floatingLabelStyle: TextStyle(
        fontWeight: FontWeight.w300,
        color: Colors.deepPurple.shade500,
      ),
      errorStyle: TextStyle(
        fontWeight: FontWeight.w300,
        color: Colors.red.shade500,
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      selectedItemColor: Colors.deepPurple.shade600,
      unselectedItemColor: Colors.grey.shade800,
    ));

OutlineInputBorder _inputBorderStyle({Color? borderColor}) {
  return OutlineInputBorder(
    borderSide: BorderSide(
      color: borderColor ?? Colors.grey.shade300,
      width: 1,
    ),
    borderRadius: BorderRadius.circular(12),
  );
}
