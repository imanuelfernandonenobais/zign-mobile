import 'dart:async';
import 'package:flutter/material.dart';

class TopNotification {
  static NotificationController? _controller;

  static void show(
      BuildContext context,
      String message,
      NotificationType type,
      ) {
    dismiss();

    _controller = NotificationController();

    final bool autoDismiss = type != NotificationType.loading;

    final IconData? iconData;
    final Color? iconColor;
    final Widget? customIcon;

    switch (type) {
      case NotificationType.success:
        iconData = Icons.check_circle;
        iconColor = Colors.green;
        customIcon = null;
        break;
      case NotificationType.failure:
        iconData = Icons.error;
        iconColor = Colors.red;
        customIcon = null;
        break;
      case NotificationType.loading:
        iconData = null;
        iconColor = null;
        customIcon = const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: Colors.black54,
          ),
        );
        break;
    }

    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      barrierDismissible: false, // biar ga ketutup klik luar
      builder: (dialogContext) {
        return WillPopScope(
          onWillPop: () async => false, // cegah tombol back nutup dialog
          child: _NotificationWidget(
            controller: _controller!,
            autoDismiss: autoDismiss,
            message: message,
            iconData: iconData,
            iconColor: iconColor,
            customIcon: customIcon,
            onDismiss: () {
              if (Navigator.of(dialogContext).canPop()) {
                Navigator.of(dialogContext).pop();
              }
              _controller = null;
            },
          ),
        );
      },
    );
  }

  static void dismiss() {
    _controller?.dismiss();
    _controller = null;
  }
}

class NotificationController {
  VoidCallback? _dismiss;

  void dismiss() {
    _dismiss?.call();
  }

  void _link(VoidCallback dismiss) {
    _dismiss = dismiss;
  }
}

enum NotificationType { success, failure, loading }

NotificationController showTopNotification(
    BuildContext context,
    String message,
    NotificationType type,
    ) {
  final controller = NotificationController();
  final bool autoDismiss = type != NotificationType.loading;

  final IconData? iconData;
  final Color? iconColor;
  final Widget? customIcon;

  switch (type) {
    case NotificationType.success:
      iconData = Icons.check_circle;
      iconColor = Colors.green;
      customIcon = null;
      break;
    case NotificationType.failure:
      iconData = Icons.error;
      iconColor = Colors.red;
      customIcon = null;
      break;
    case NotificationType.loading:
      iconData = null;
      iconColor = null;
      customIcon = const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: Colors.black54,
        ),
      );
      break;
  }

  final overlayState = Overlay.of(context);
  final existingEntry = overlayState.context.findAncestorStateOfType<_NotificationWidgetState>();
  existingEntry?.dismiss();

  late OverlayEntry overlayEntry;

  overlayEntry = OverlayEntry(
    builder: (context) {
      return _NotificationWidget(
        controller: controller,
        autoDismiss: autoDismiss,
        message: message,
        iconData: iconData,
        iconColor: iconColor,
        customIcon: customIcon,
        onDismiss: () {
          try {
            overlayEntry.remove();
          } catch (e) {
            // Do nothing
          }
        },
      );
    },
  );

  overlayState.insert(overlayEntry);
  return controller;
}

class _NotificationWidget extends StatefulWidget {
  final NotificationController controller;
  final bool autoDismiss;
  final String message;
  final IconData? iconData;
  final Color? iconColor;
  final Widget? customIcon;
  final VoidCallback onDismiss;

  const _NotificationWidget({
    required this.controller,
    required this.autoDismiss,
    required this.message,
    this.iconData,
    this.iconColor,
    this.customIcon,
    required this.onDismiss,
  });

  @override
  _NotificationWidgetState createState() => _NotificationWidgetState();
}

class _NotificationWidgetState extends State<_NotificationWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  Timer? _dismissTimer;

  void dismiss() {
    if (mounted && !_controller.isAnimating) {
      _controller.reverse().then((_) {
        if (mounted) {
          widget.onDismiss();
        }
      });
    }
  }

  @override
  void initState() {
    super.initState();
    widget.controller._link(dismiss);

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    ));

    _controller.forward();

    if (widget.autoDismiss) {
      _dismissTimer = Timer(const Duration(seconds: 2), dismiss);
    }
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.only(top: 20),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(30),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.customIcon != null)
                    widget.customIcon!
                  else if (widget.iconData != null)
                    Icon(widget.iconData, color: widget.iconColor),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      widget.message,
                      style: const TextStyle(color: Colors.black, fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}