import 'package:flutter/cupertino.dart';
import 'package:zign/common/utils/font.dart';

class ProfileScreen extends StatefulWidget {
  @override
  State<ProfileScreen> createState(){
    return _ProfileScreenState();
  }
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Center(
        child : Text(
            "Profile" , style : AppFont.getFont(scale: AppFontTypeScale.bodyDefaultMedium)
        )
    );
  }
}