import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:eco_rider_user/Api%20services/api_services/apiConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

import 'Colors.dart';

String resolveImageUrl(String? path) {
  if (path == null) return '';
  final trimmed = path.trim();
  if (trimmed.isEmpty || trimmed == 'null') return '';
  if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
    return trimmed;
  }
  final normalized = trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;
  return '$imageUrl$normalized';
}

Future<BitmapDescriptor> bitmapFromNetworkImage(
  String? imagePath, {
  int? targetWidth,
}) async {
  final width = targetWidth ?? _markerPixelWidth();
  final url = resolveImageUrl(imagePath);
  if (url.isEmpty) {
    return _defaultDriverMarker();
  }

  try {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode != 200) {
      return _defaultDriverMarker();
    }

    final codec = await ui.instantiateImageCodec(
      response.bodyBytes,
      targetWidth: width,
    );
    final frame = await codec.getNextFrame();
    final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) {
      return _defaultDriverMarker();
    }

    return BitmapDescriptor.fromBytes(data.buffer.asUint8List());
  } catch (_) {
    return _defaultDriverMarker();
  }
}

const String ecoRiderLogoMarkerAsset = 'assets/images/location.png';
const String carMarkerFallbackAsset = 'assets/images/driving.png';
const double _mapCarMarkerLogicalSize = 36;

int _markerPixelWidth() {
  final dpr = ui.PlatformDispatcher.instance.views.first.devicePixelRatio;
  return (_mapCarMarkerLogicalSize * dpr).round().clamp(54, 105);
}

Future<BitmapDescriptor> _bitmapFromAsset(String assetPath) async {
  final byteData = await rootBundle.load(assetPath);
  final codec = await ui.instantiateImageCodec(
    byteData.buffer.asUint8List(),
    targetWidth: _markerPixelWidth(),
  );
  final frame = await codec.getNextFrame();
  final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
  if (data == null) {
    throw Exception('Could not encode marker image');
  }
  return BitmapDescriptor.fromBytes(data.buffer.asUint8List());
}

Future<BitmapDescriptor> ecoRiderMapMarkerIcon() async {
  try {
    return await _bitmapFromAsset(ecoRiderLogoMarkerAsset);
  } catch (_) {
    try {
      return await _bitmapFromAsset(carMarkerFallbackAsset);
    } catch (_) {
      return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
    }
  }
}

Future<BitmapDescriptor> carMapMarkerIcon() => ecoRiderMapMarkerIcon();

Future<BitmapDescriptor> _defaultDriverMarker() async {
  return carMapMarkerIcon();
}

/// Round profile photo; shows a person icon when there is no usable image.
Widget buildAvatar(String? path, {double radius = 36}) {
  return CircleAvatar(
    radius: radius,
    backgroundColor: AppColors.whiteTemp,
    child: ClipOval(
      child: buildNetworkImage(
        path,
        height: radius * 2,
        width: radius * 2,
        errorWidget: Icon(
          Icons.person,
          size: radius * 1.2,
          color: AppColors.primary,
        ),
      ),
    ),
  );
}

Widget buildNetworkImage(
  String? path, {
  double? height,
  double? width,
  BoxFit fit = BoxFit.cover,
  BorderRadius? borderRadius,
  Widget? placeholder,
  Widget? errorWidget,
}) {
  final url = resolveImageUrl(path);
  final child = url.isEmpty
      ? (errorWidget ??
          Icon(Icons.person, size: height != null ? height * 0.6 : 30))
      : CachedNetworkImage(
          imageUrl: url,
          height: height,
          width: width,
          fit: fit,
          placeholder: (_, __) =>
              placeholder ??
              SizedBox(
                height: height,
                width: width,
                child: const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
          errorWidget: (_, __, ___) =>
              errorWidget ??
              Icon(Icons.person, size: height != null ? height * 0.6 : 30),
        );

  if (borderRadius != null) {
    return ClipRRect(borderRadius: borderRadius, child: child);
  }
  return child;
}
