import 'dart:collection';

import 'package:flutter/material.dart';

class BottomSheetManager {
  static final Queue<Future<void> Function()> _bottomSheetQueue = Queue();
  static bool _isShowingBottomSheet = false;

  static void showBottomSheet({required Future<void> Function() bottomSheet}) {
    _bottomSheetQueue.add(bottomSheet);
    _processNext();
  }

  static Future<void> dismiss(BuildContext context , {int? delayInMills}) async {
    if (_isShowingBottomSheet) {
      try {
        await Future.delayed(Duration(milliseconds: delayInMills ?? 300), () {
          if (context.mounted) {
            Navigator.pop(context);
          }
        });
      } catch (e) {
        print("Error dismissing bottom sheet: $e");
      } finally {
        _isShowingBottomSheet = false;
      }
    }
  }

  static Future<void> _processNext() async {
    if (_isShowingBottomSheet || _bottomSheetQueue.isEmpty) {
      return;
    }

    _isShowingBottomSheet = true;
    final task = _bottomSheetQueue.removeFirst();

    try {
      await task();
    } catch (e) {
      print("Error showing bottom sheet: $e");
    } finally {
      _isShowingBottomSheet = false;
      _processNext();
    }
  }
}