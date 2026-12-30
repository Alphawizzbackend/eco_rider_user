import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Api services/api_services/apiBasehelper.dart';
import '../Api services/api_services/apiStrings.dart';
import '../Helper/Colors.dart';
import '../Helper/image_helper.dart';

/// Sends one rating. Returns the message of the server when it was refused,
/// null when it was saved.
typedef SubmitRating = Future<String?> Function(int stars, String comment);

/// Asks the customer to rate the driver of one completed ride.
/// Completes with true when the rating was saved, otherwise false.
Future<bool> showRateDriverDialog(
  BuildContext context, {
  required String bookingId,
  required String driverId,
  String? driverName,
  String? driverImage,
  SubmitRating? submit,
}) async {
  final saved = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => RateDriverDialog(
      driverName: driverName,
      driverImage: driverImage,
      submit: submit ??
          (stars, comment) => _sendRating(bookingId, driverId, stars, comment),
    ),
  );
  return saved ?? false;
}

Future<String?> _sendRating(
    String bookingId, String driverId, int stars, String comment) async {
  final prefs = await SharedPreferences.getInstance();
  final reply = await apiBaseHelper.postAPICall(addReview, {
    'booking_id': bookingId,
    'driver_id': driverId,
    'user_id': prefs.getString('userId').toString(),
    'rating': stars.toString(),
    // Older servers refuse an empty comment.
    'comments': comment.isEmpty ? 'No Comments' : comment,
  });
  if (reply['status'] == true) return null;
  return reply['message']?.toString() ?? 'The rating could not be saved';
}

class RateDriverDialog extends StatefulWidget {
  const RateDriverDialog({
    Key? key,
    required this.submit,
    this.driverName,
    this.driverImage,
  }) : super(key: key);

  final SubmitRating submit;
  final String? driverName;
  final String? driverImage;

  @override
  State<RateDriverDialog> createState() => _RateDriverDialogState();
}

class _RateDriverDialogState extends State<RateDriverDialog> {
  static const _words = ['', 'Very bad', 'Bad', 'Okay', 'Good', 'Excellent'];

  final _comment = TextEditingController();
  int _stars = 0;
  bool _sending = false;
  bool _saved = false;
  String? _error;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_sending || _saved || _stars == 0) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _sending = true;
      _error = null;
    });
    String? problem;
    try {
      problem = await widget.submit(_stars, _comment.text.trim());
    } catch (e) {
      // The stars and the text stay, so the customer can simply try again.
      problem = '$e';
    }
    if (!mounted) return;
    setState(() {
      _sending = false;
      _error = problem;
      _saved = problem == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final name = (widget.driverName ?? '').trim();
    return PopScope(
      canPop: !_sending,
      child: Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: _saved ? _thanks() : _form(name),
          ),
        ),
      ),
    );
  }

  Widget _thanks() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 20),
        const Icon(Icons.check_circle, color: AppColors.success, size: 64),
        const SizedBox(height: 12),
        const Text(
          'Thank you!',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        const Text(
          'Your rating has been saved.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.onSurfaceMuted),
        ),
        const SizedBox(height: 20),
        _button('Done', () => Navigator.of(context).pop(true)),
      ],
    );
  }

  Widget _form(String name) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: IconButton(
            tooltip: 'Close',
            icon: const Icon(Icons.close, color: AppColors.onSurfaceMuted),
            onPressed: _sending ? null : () => Navigator.of(context).pop(false),
          ),
        ),
        buildAvatar(widget.driverImage, radius: 34),
        const SizedBox(height: 12),
        const Text(
          'Rate Your Driver',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          name.isEmpty
              ? 'How was your ride?'
              : 'How was your ride with $name?',
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.onSurfaceMuted),
        ),
        const SizedBox(height: 14),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int star = 1; star <= 5; star++)
                Semantics(
                  selected: star <= _stars,
                  child: IconButton(
                    key: ValueKey('star$star'),
                    tooltip: '$star star${star == 1 ? '' : 's'}',
                    iconSize: 40,
                    padding: const EdgeInsets.all(4),
                    icon: Icon(
                      star <= _stars
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: star <= _stars ? Colors.amber : Colors.grey,
                    ),
                    onPressed:
                        _sending ? null : () => setState(() => _stars = star),
                  ),
                ),
            ],
          ),
        ),
        Text(
          _stars == 0 ? 'Tap a star to rate' : _words[_stars],
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _comment,
          enabled: !_sending,
          minLines: 2,
          maxLines: 4,
          maxLength: 500,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'Write a review (optional)',
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 4),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.error),
          ),
        ],
        const SizedBox(height: 12),
        _button(
          _error == null ? 'Submit Rating' : 'Try Again',
          _stars == 0 || _sending ? null : _submit,
          loading: _sending,
        ),
      ],
    );
  }

  Widget _button(String text, VoidCallback? onPressed, {bool loading = false}) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor:
              loading ? AppColors.primary : Colors.grey.shade300,
        ),
        onPressed: onPressed,
        child: loading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2.5, color: Colors.white),
              )
            : Text(text,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      ),
    );
  }
}
