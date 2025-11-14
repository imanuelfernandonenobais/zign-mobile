import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:zign/common/core/utils/font.dart';

class MainScreen extends StatefulWidget {
  @override
  State<MainScreen> createState(){
    return _MainScreenState();
  }
}

class _MainScreenState extends State<MainScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body : Center(
        child : Text(
          "This is the main screen",
          style : AppFont.getFont(scale: AppFontTypeScale.bodyDefaultMedium)
        )
      )
    );
  }
}