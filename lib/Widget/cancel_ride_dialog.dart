import 'package:flutter/material.dart';

import '../Helper/Colors.dart';

/// Asks for a reason and cancels the ride. Completes with true when the server
/// cancelled it, with false when it refused, with null when the customer keeps
/// the ride.
Future<bool?> showCancelRideDialog(
  BuildContext context, {
  required Future<List<String>> Function() loadReasons,
  required Future<String?> Function(String reason) cancel,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => CancelRideDialog(loadReasons: loadReasons, cancel: cancel),
  );
}

class CancelRideDialog extends StatefulWidget {
  const CancelRideDialog(
      {Key? key, required this.loadReasons, required this.cancel})
      : super(key: key);

  final Future<List<String>> Function() loadReasons;

  /// Returns null when the ride was cancelled, otherwise the reason why not.
  final Future<String?> Function(String reason) cancel;

  @override
  State<CancelRideDialog> createState() => _CancelRideDialogState();
}

class _CancelRideDialogState extends State<CancelRideDialog> {
  List<String>? _reasons;
  String? _reason;
  String? _error;
  bool _sending = false;
  bool _refused = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _reasons = null;
      _error = null;
    });
    List<String> reasons = [];
    try {
      reasons = await widget.loadReasons();
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _reasons = reasons;
      if (reasons.isEmpty) _error = 'The reasons could not be loaded.';
    });
  }

  Future<void> _cancel() async {
    if (_sending || _reason == null) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    String? problem;
    bool refused = false;
    try {
      problem = await widget.cancel(_reason!);
      refused = problem != null;
    } catch (e) {
      problem = '$e';
    }
    if (!mounted) return;
    if (problem == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _sending = false;
      _error = problem;
      _refused = refused;
    });
  }

  @override
  Widget build(BuildContext context) {
    final reasons = _reasons;
    return PopScope(
      canPop: !_sending,
      child: AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Cancel this ride?',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        content: SizedBox(
          width: 360,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                    'Please tell us why. A cancelled ride cannot be restored.'),
                const SizedBox(height: 16),
                if (reasons == null)
                  const Center(child: CircularProgressIndicator())
                else if (reasons.isNotEmpty)
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: _reason,
                    decoration: const InputDecoration(labelText: 'Reason'),
                    items: [
                      for (final reason in reasons)
                        DropdownMenuItem(
                          value: reason,
                          child: Text(reason, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: _sending
                        ? null
                        : (value) => setState(() => _reason = value),
                  ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!,
                      style: const TextStyle(color: AppColors.error)),
                ],
                if (reasons != null && reasons.isEmpty)
                  TextButton(onPressed: _load, child: const Text('Try again')),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _sending
                ? null
                : () => Navigator.of(context).pop(_refused ? false : null),
            child: Text(_refused ? 'Close' : 'Keep Ride'),
          ),
          if (!_refused)
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              onPressed: _reason == null || _sending ? null : _cancel,
              child: _sending
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white),
                    )
                  : const Text('Cancel Ride'),
            ),
        ],
      ),
    );
  }
}
