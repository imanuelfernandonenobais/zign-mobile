import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:zign/common/utils/font.dart';

class MainScreen extends StatefulWidget {
  final bool? isKycCompleted;
  MainScreen({this.isKycCompleted});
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
        child : Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
                "This is the main screen",
                style : AppFont.getFont(scale: AppFontTypeScale.bodyDefaultMedium)
            ),
            if(widget.isKycCompleted != null && widget.isKycCompleted == true)
              Padding(
                padding : const EdgeInsets.only(top : 6),
                child : Text("Congratulations!. You have completed all of the eKYC process" ,
                  style : AppFont.getFont(scale: AppFontTypeScale.bodyDefaultMedium) , textAlign: TextAlign.center,)
              )
          ],
        )
      )
    );
  }
}