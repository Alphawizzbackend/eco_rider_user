import 'package:flutter/material.dart';

/// Asks before the account is deleted and shows the answer of the server.
/// Returns true when the account is gone.
///
/// [send] repeats the request with confirmed = true after the customer
/// accepted to lose the money that is still in the wallet.
Future<bool> askDeleteAccount(BuildContext context,
    Future<dynamic> Function(bool confirmed) send) async {
  final yes = await _ask(
      context,
      'Delete account?',
      'Your account and your personal data are deleted. '
          'This cannot be undone and you cannot sign in with it again.');
  if (yes != true || !context.mounted) return false;

  dynamic answer = await _wait(context, send(false));
  if (answer is Map && answer['needs_confirm'] == true) {
    if (!context.mounted) return false;
    final lose = await _ask(context, 'Money in your wallet',
        '${answer['message'] ?? ''}\n\nDelete the account anyway?');
    if (lose != true || !context.mounted) return false;
    answer = await _wait(context, send(true));
  }
  if (answer is Map && answer['status'] == true) return true;
  if (context.mounted) {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Account not deleted'),
        content: Text((answer is Map ? answer['message'] : null)?.toString() ??
            'Please check your internet connection and try again.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }
  return false;
}

Future<bool?> _ask(BuildContext context, String title, String text) =>
    showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(text),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep account')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

/// Shows a waiting sign while the request runs. A failed request gives null.
Future<dynamic> _wait(BuildContext context, Future<dynamic> request) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
          canPop: false, child: Center(child: CircularProgressIndicator())));
  dynamic answer;
  try {
    answer = await request;
  } catch (_) {}
  if (navigator.mounted) navigator.pop();
  return answer;
}
