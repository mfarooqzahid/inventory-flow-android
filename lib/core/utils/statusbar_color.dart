import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

void setStatusbarIconColor(Brightness brightness, {Color? statusBarColor}) {
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: statusBarColor ?? Colors.transparent,
      statusBarIconBrightness: brightness,
    ),
  );
}
