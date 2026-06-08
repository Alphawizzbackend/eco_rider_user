import 'package:eco_rider_user/Helper/Colors.dart';
import 'package:eco_rider_user/Helper/responsive.dart';
import 'package:flutter/material.dart';

class ResponsiveOverlayCard extends StatelessWidget {
  final Widget child;
  final OverlayCardType type;
  final bool scrollable;
  final EdgeInsetsGeometry? padding;

  const ResponsiveOverlayCard({
    super.key,
    required this.child,
    required this.type,
    this.scrollable = true,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: padding ??
          EdgeInsets.symmetric(horizontal: Responsive.hPadding(context)),
      child: child,
    );

    return Positioned(
      top: Responsive.cardTop(context, type),
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: scrollable
            ? SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: content,
              )
            : content,
      ),
    );
  }
}

class ResponsiveFillCard extends StatelessWidget {
  final Widget child;
  final OverlayCardType type;
  final bool scrollable;
  final EdgeInsetsGeometry? padding;

  const ResponsiveFillCard({
    super.key,
    required this.child,
    required this.type,
    this.scrollable = true,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: Responsive.cardTop(context, type)),
      height: Responsive.height(context) - Responsive.cardTop(context, type),
      width: double.infinity,
      padding: padding ??
          EdgeInsets.symmetric(horizontal: Responsive.hPadding(context)),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: scrollable
          ? SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: child,
            )
          : child,
    );
  }
}
