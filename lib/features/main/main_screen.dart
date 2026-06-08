import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zign/common/utils/assets_id.dart';
import 'package:zign/core/constants/app_colors.dart';
import 'package:zign/features/main/signature/signature_screen.dart';
import 'package:zign/features/main/help/help_screen.dart';
import 'package:zign/features/main/home/home_screen.dart';
import 'package:zign/features/main/profile/profile_screen.dart' show ProfileScreen;
import 'package:zign/gen/assets.gen.dart';
import 'package:zign/languages/app_localizations.dart';
import 'package:zign/languages/app_localizations_en.dart';

class MainScreen extends StatefulWidget {
  final bool? isKycCompleted;
  MainScreen({this.isKycCompleted});
  @override
  State<MainScreen> createState() {
    return _MainScreenState();
  }
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  static List<Widget> _pages = <Widget>[
    HomeScreen(),
    SignatureScreen(),
    ProfileScreen(),
    HelpScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "ESIGN",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner, color: Colors.black87),
            onPressed: () => context.pushNamed('qrScanner'),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none_outlined,
                color: Colors.black87),
            onPressed: () {},
          ),
        ],
      ),
      body: _pages.elementAt(_selectedIndex),

      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        elevation: 8.0,
        shadowColor: Colors.black.withOpacity(0.1),
        notchMargin: 0.0,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              _buildTabItem(
                index: 0,
                icon: getAssets(Assets.icons.icDocument).toSvgPicture(width : 25 , height : 25 , color : _selectedIndex == 0 ? AppColors.primaryColor : AppColors.gray4),
                activeIcon: Icons.home,
                label: loc?.documentsTitle ?? "",
              ),
              _buildTabItem(
                index: 1,
                icon: getAssets(Assets.icons.icSignature2).toSvgPicture(width : 25 , height : 25 , color : _selectedIndex == 1 ? AppColors.primaryColor : AppColors.gray4),
                activeIcon: Icons.edit,
                label: loc?.signatureTitle ?? "",
              ),
              _buildTabItem(
                index: 2,
                icon: getAssets(Assets.icons.icProfile).toSvgPicture(width : 25 , height : 25 , color : _selectedIndex == 2 ? AppColors.primaryColor : AppColors.gray4),
                activeIcon: Icons.person,
                label: loc?.profileTitle ?? "",
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabItem({
    required int index,
    required Widget icon,
    required IconData activeIcon,
    required String label,
  }) {
    final bool isSelected = _selectedIndex == index;
    final Color activeColor = Colors.pink;
    final Color inactiveColor = Colors.grey;

    return Expanded(
      child: InkWell(
        onTap: () => _onItemTapped(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
