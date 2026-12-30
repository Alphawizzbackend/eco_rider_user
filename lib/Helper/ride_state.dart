import 'package:flutter/material.dart';

/// What a booking's `status` and `accept_reject` mean together. One place, so
/// the list, the details, the cancel button and the rating always agree.
///
/// accept_reject: 0 waiting, 1 accepted, 3 completed, 4 cancelled by the
/// customer or automatically, 5 given back by the driver, 6 started.
class RideState {
  RideState(String? status, dynamic acceptReject, {String? cancelRide})
      : _status = (status ?? '').toLowerCase().trim(),
        _state = (acceptReject ?? '0').toString().trim(),
        _cancelRide = cancelRide;

  final String _status;
  final String _state;
  final String? _cancelRide;

  bool get isCancelled =>
      _status == 'cancelled' || (_status == 'processing' && _state == '4');

  bool get isComplete => _status == 'complete';

  bool get isClosed => isCancelled || isComplete;

  bool get isStarted => !isClosed && (_state == '6' || _status == 'accepted');

  /// The server allows it until the driver starts the ride.
  bool get canCancel => !isClosed && !isStarted && _state != '3';

  /// Only a ride that really ended can be rated.
  bool get canRate => isComplete && _state == '3';

  String get text {
    if (isCancelled) {
      return _status == 'cancelled' && (_cancelRide == '1' || _state == '2')
          ? 'Rejected'
          : 'Cancelled';
    }
    if (isComplete) return 'Completed';
    if (isStarted) return 'Started';
    if (_status == 'processing' && _state == '1') return 'Accepted';
    if (_status == 'processing' && _state == '2') return 'Rejected';
    return 'Processing';
  }

  Color get color {
    switch (text) {
      case 'Accepted':
        return Colors.blue;
      case 'Started':
        return Colors.teal;
      case 'Completed':
        return Colors.green;
      case 'Cancelled':
        return Colors.red;
      case 'Rejected':
        return Colors.deepOrange;
      default:
        return Colors.orange;
    }
  }
}
