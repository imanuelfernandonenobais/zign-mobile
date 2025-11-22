import 'package:flutter/cupertino.dart';
import 'package:zign/common/utils/font.dart';

class HelpScreen extends StatefulWidget {
  @override
  State<HelpScreen> createState(){
    return _HelpScreenState();
  }
}

class _HelpScreenState extends State<HelpScreen> {
  @override
  Widget build(BuildContext context) {
    return Center(
        child : Text(
            "Help" , style : AppFont.getFont(scale: AppFontTypeScale.bodyDefaultMedium)
        )
    );
  }
}