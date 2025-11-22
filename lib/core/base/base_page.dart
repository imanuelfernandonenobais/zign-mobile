import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';
import 'package:zign/common/utils/assets_id.dart';
import 'package:zign/common/utils/font.dart';
import 'package:zign/common/utils/utils.dart';
import 'package:zign/core/constants/app_colors.dart';
import 'package:zign/gen/assets.gen.dart';
import 'package:zign/languages/app_localizations.dart';

class BasePage extends StatefulWidget {
  final String? title;

  final Widget? child;

  final bool? showSeparator;

  final Color? backgroundColor;
  final Color? appBarBackgroundColor;

  final List<Widget>? actions;
  final Widget? leadingWidget;
  final double? leadingWidth;

  final Widget? titleWidget;

  final String? subtitle;

  final bool? resizeToAvoidBottomInset;
  final bool? canPop;

  final Color? titleColor;
  final Color? backButtonColor;
  final IconThemeData? iconTheme;
  final VoidCallback? onLeftClick;
  final bool? hideAppBar;
  final bool? safeBottom;
  final bool? safeTop;
  final bool? extendBodyBehindAppBar;
  final SystemUiOverlayStyle? systemUiOverlayStyle;
  final bool? centeredTitle;
  final bool forceHideBackButton;
  final Widget? trailingWidget;
  final PreferredSizeWidget? customAppBar;
  final FutureOr<bool> Function()? onBackPressed;

  const BasePage(
      {super.key,
        this.child,
        this.title,
        this.resizeToAvoidBottomInset,
        this.showSeparator,
        this.appBarBackgroundColor,
        this.backgroundColor = Colors.white,
        this.actions,
        this.leadingWidget,
        this.leadingWidth,
        this.titleWidget,
        this.titleColor,
        this.subtitle,
        this.iconTheme,
        this.backButtonColor,
        this.onLeftClick,
        this.hideAppBar,
        this.safeBottom,
        this.canPop = false,
        this.extendBodyBehindAppBar,
        this.systemUiOverlayStyle,
        this.centeredTitle = true,
        this.safeTop,
        this.trailingWidget,
        this.forceHideBackButton = false,
        this.onBackPressed,
        this.customAppBar,
      });

  @override
  State<BasePage> createState() => _BasePageState();
}

class _BasePageState extends State<BasePage> {
  bool isShowingPopup = false;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    Widget bodyWidget = widget.child ?? Container();
    if ((widget.safeTop ?? true) || (widget.safeBottom ?? true)) {
      bodyWidget = SafeArea(
        top: widget.safeTop ?? true,
        bottom: widget.safeBottom ?? true,
        child: bodyWidget,
      );
    }

    return PopScope(
        canPop: widget.canPop ?? false,
        onPopInvoked: (didPop) async {
          if(didPop) return;
          if (widget.onBackPressed != null) {
            final allowPop = await widget.onBackPressed!();
            if (allowPop) {
              if (context.canPop()) {
                context.pop();
              }
            }
            return;
          }

          // Default: pop biasa
          if (context.canPop()) {
            context.pop();
          }
        },
        child : GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          behavior: HitTestBehavior.opaque,
          child: Scaffold(
            resizeToAvoidBottomInset: widget.resizeToAvoidBottomInset,
            backgroundColor: widget.backgroundColor,
            extendBodyBehindAppBar: widget.extendBodyBehindAppBar ?? false,
            appBar: widget.hideAppBar == true
                ? null
                : widget.customAppBar ??
                PreferredSize(
                    preferredSize:
                    Size.fromHeight(47.0 + ((widget.subtitle?.isEmpty ?? true) ? 0 : 8)),
                    child: _appBar(context)),
            body: bodyWidget,
          ),
        )
    );
  }

  AppBar _appBar(BuildContext context) {
    final canPop = GoRouter.of(context).canPop();

    final bool isExtended = widget.extendBodyBehindAppBar ?? false;
    final Color finalAppBarColor = isExtended
        ? widget.appBarBackgroundColor ?? Colors.transparent
        : widget.appBarBackgroundColor ?? widget.backgroundColor ?? Colors.white;

    return AppBar(
      systemOverlayStyle: widget.systemUiOverlayStyle,
      scrolledUnderElevation: 0,
      iconTheme: widget.iconTheme ??
          IconThemeData(
            color: isExtended ? Colors.white : Colors.black,
          ),
      elevation: 0,
      centerTitle: widget.centeredTitle,
      actions: [
        if (widget.actions != null) ...widget.actions!,
        if (widget.trailingWidget != null)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: widget.trailingWidget!,
          ),
      ],
      title: appBarTitleWidget(),
      automaticallyImplyLeading: false,
      leading: (canPop || widget.leadingWidget != null) && !widget.forceHideBackButton
        ? Builder(
          builder: (BuildContext context) {
            return appBarLeftWidget(context, widget.backButtonColor);
          },
        )
        : null,
      backgroundColor: finalAppBarColor,
      leadingWidth: this.widget.leadingWidth,
      bottom: (widget.showSeparator ?? false)
          ? PreferredSize(
          preferredSize: Size.fromHeight(0.2),
          child: Container(
            color: paleLilacColor(),
            height: Adapt.onepx(),
          ))
          : PreferredSize(
        preferredSize: Size.zero,
        child: Container(),
      ),
    );
  }

  Widget appBarTitleWidget() {
    if (widget.titleWidget != null) {
      return widget.titleWidget!;
    }

    return Column(
      children: [
        Text(
          widget.title ?? "" , style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault , color : widget.titleColor ?? AppColors.black1)
        ),
        if (widget.subtitle?.isNotEmpty ?? false)
          Container(
            margin : EdgeInsets.only(top : 4),
            child : Text(widget.subtitle ?? "" , style : AppFont.getFont(scale: AppFontTypeScale.caption , color : grayColor()))
          )
      ],
    );
  }

  Widget appBarLeftWidget(BuildContext context, Color? color) {
    if (widget.leadingWidget != null) {
      return widget.leadingWidget!;
    }
    return AppBarLeftBackWidget(
      onPressed: widget.onLeftClick ??
              () {
        Navigator.pop(context);
          },
      color: color,
    );
  }
}

class AppBarLeftBackWidget extends StatelessWidget {
  final VoidCallback? onPressed;
  final Color? color;

  const AppBarLeftBackWidget({super.key, this.onPressed,this.color});

  @override
  Widget build(BuildContext context) {
    return IconButton(
        iconSize: 22,
        splashRadius: 22,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(0),
        icon: getAssets(Assets.icons.arrowBackIconBlack).toSvgPicture(color: color),
        onPressed: onPressed);
  }
}
