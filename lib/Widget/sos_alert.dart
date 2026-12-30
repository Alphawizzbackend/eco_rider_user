import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '../Api services/api_services/apiConstants.dart';

class SosResult {
  const SosResult(this.sent, this.message);

  final bool sent;
  final String message;
}

/// Tells the server that this customer needs help. The server takes the
/// customer from the login token, finds the current ride, and informs the
/// emergency contacts and the EcoRider team. Returns the text to show.
///
/// Never says that an alert was sent when the server did not confirm it.
Future<SosResult> sendSosAlert(
    {Future<Position?> Function() locate = sosPosition}) async {
  const notSent = SosResult(false,
      'SOS alert could NOT be sent. Call your local emergency number now.');
  final position = await locate();
  try {
    final response =
        await http.post(Uri.parse('${baseUrl1}Sos/trigger_passenger'), body: {
      if (position != null) 'latitude': '${position.latitude}',
      if (position != null) 'longitude': '${position.longitude}',
    }).timeout(const Duration(seconds: 40));
    final data = jsonDecode(response.body);
    final message = data is Map ? data['message'] : null;
    if (response.statusCode != 200 || message is! String || message.isEmpty) {
      return notSent;
    }
    return SosResult(data['status'] == 'success', message);
  } catch (_) {
    return notSent;
  }
}

/// A quick position. The alert is more important than the place, so there is
/// no long wait, and no position is no reason to stop.
Future<Position?> sosPosition() async {
  try {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission()
          .timeout(const Duration(seconds: 15));
    }
    return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 6)));
  } catch (_) {
    try {
      return await Geolocator.getLastKnownPosition();
    } catch (_) {
      return null;
    }
  }
}

/// The button in the emergency window. Asks once before it sends.
class SosAlertButton extends StatefulWidget {
  const SosAlertButton({super.key, this.send = sendSosAlert});

  final Future<SosResult> Function() send;

  @override
  State<SosAlertButton> createState() => _SosAlertButtonState();
}

class _SosAlertButtonState extends State<SosAlertButton> {
  bool _sending = false;
  SosResult? _result;

  Future<void> _press() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send an SOS alert?'),
        content: const Text(
            'Your emergency contacts and the EcoRider team get your name, phone number and location.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('No')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child:
                  const Text('Send now', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (yes != true || !mounted || _sending) return;
    setState(() => _sending = true);
    final result = await widget.send();
    if (!mounted) return;
    setState(() {
      _sending = false;
      _result = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _sending ? null : _press,
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14)),
            icon: const Icon(Icons.sos),
            label: Text(_sending ? 'Sending...' : 'Send SOS alert'),
          ),
        ),
        if (result != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              result.message,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color:
                      result.sent ? Colors.green.shade800 : Colors.red.shade900),
            ),
          ),
      ],
    );
  }
}
