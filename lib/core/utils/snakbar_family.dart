import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

void _showToast({required String message, required Color color}) {
  Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      backgroundColor: color,
      textColor: Colors.white,
      fontSize: 16.0);
}

void showErrorToast({required String message}) {
  _showToast(
    message: message,
    color: Colors.red,
  );
}

void showInfoToast({required String message}) {
  _showToast(
    message: message,
    color: Colors.grey.shade800,
  );
}

void showSuccessToast({required String message}) {
  _showToast(
    message: message,
    color: Colors.green,
  );
}
