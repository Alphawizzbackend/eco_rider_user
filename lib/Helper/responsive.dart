import 'package:flutter/material.dart';

enum OverlayCardType {
  authLogin,
  authSignup,
  authVerify,
  authForget,
  profile,
  secondary,
  driverBooking,
  bookingManagement,
  homeHeader,
  orderDetails,
}

class Responsive {
  static double width(BuildContext context) =>
      MediaQuery.of(context).size.width;

  static double height(BuildContext context) =>
      MediaQuery.of(context).size.height;

  static double safeTop(BuildContext context) =>
      MediaQuery.of(context).padding.top;

  static double safeBottom(BuildContext context) =>
      MediaQuery.of(context).padding.bottom;

  static bool isSmallPhone(BuildContext context) => height(context) < 680;

  static bool isMediumPhone(BuildContext context) {
    final h = height(context);
    return h >= 680 && h < 820;
  }

  static bool isLargePhone(BuildContext context) => height(context) >= 820;

  static bool isTablet(BuildContext context) => width(context) >= 600;

  static double hPadding(BuildContext context) {
    final w = width(context);
    if (isTablet(context)) return 32;
    if (w < 360) return 14;
    return 20;
  }

  static double logoSize(BuildContext context) {
    return (width(context) * 0.34).clamp(100.0, 150.0);
  }

  static double fontSize(BuildContext context, double base) {
    final w = width(context);
    if (w < 360) return base - 1;
    if (isTablet(context)) return base + 2;
    return base;
  }

  static double cardTop(BuildContext context, OverlayCardType type) {
    final h = height(context);

    switch (type) {
      case OverlayCardType.authLogin:
        if (isSmallPhone(context)) return h * 0.27;
        if (isMediumPhone(context)) return h * 0.29;
        return h * 0.30;

      case OverlayCardType.authSignup:
        if (isSmallPhone(context)) return h * 0.33;
        if (isMediumPhone(context)) return h * 0.35;
        return h * 0.36;

      case OverlayCardType.authVerify:
      case OverlayCardType.authForget:
        if (isSmallPhone(context)) return h * 0.26;
        if (isMediumPhone(context)) return h * 0.28;
        return h * 0.29;

      case OverlayCardType.profile:
        if (isSmallPhone(context)) return h * 0.18;
        if (isMediumPhone(context)) return h * 0.20;
        return h * 0.22;

      case OverlayCardType.secondary:
        if (isSmallPhone(context)) return h * 0.11;
        return h * 0.10;

      case OverlayCardType.driverBooking:
        if (isSmallPhone(context)) return h * 0.13;
        return h * 0.15;

      case OverlayCardType.bookingManagement:
        if (isSmallPhone(context)) return h * 0.11;
        return h * 0.10;

      case OverlayCardType.homeHeader:
        if (isSmallPhone(context)) return h / 10.5;
        return h / 9;

      case OverlayCardType.orderDetails:
        if (isSmallPhone(context)) return h / 8;
        return h / 7.5;
    }
  }

  static double backgroundCardTop(BuildContext context, OverlayCardType type) {
    return cardTop(context, type);
  }

  static double headerOffset(BuildContext context) {
    if (isSmallPhone(context)) return height(context) / 14;
    return height(context) / 12;
  }
}
