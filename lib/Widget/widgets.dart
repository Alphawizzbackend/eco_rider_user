import 'package:flutter/material.dart';

import '../Helper/Constants.dart';

Widget text(String text,
    {var fontSize = textSizeMedium,
    textColor = const Color(0xffffffff),
    var fontFamily = fontRegular,
    var isCentered = false,
    var isEnd = false,
    var maxLine = 2,
    var latterSpacing = 0.25,
    var textAllCaps = false,
    var isLongText = false,
    var overFlow = false,
    var decoration = false,
    var under = false,
    fontWeight}) {
  return Text(
    textAllCaps ? text.toUpperCase() : text,
    textAlign: isCentered
        ? TextAlign.center
        : isEnd
            ? TextAlign.end
            : TextAlign.start,
    maxLines: isLongText ? null : maxLine,
    softWrap: true,
    overflow: overFlow ? TextOverflow.ellipsis : TextOverflow.clip,
    style: TextStyle(
        fontWeight: fontWeight ?? FontWeight.normal,
        fontFamily: fontFamily,
        fontSize: double.parse(fontSize.toString()),
        color: textColor,
        height: 1.5,
        letterSpacing: latterSpacing,
        decoration: decoration
            ? TextDecoration.lineThrough
            : under
                ? TextDecoration.underline
                : TextDecoration.none),
  );
}

const String documentsPendingText = 'Documents Pending Verification';

/// Only an explicit "not verified" counts: an older server does not send it.
bool documentsPending(dynamic isVerified) =>
    isVerified != null &&
    isVerified.toString().isNotEmpty &&
    isVerified.toString() != 'null' &&
    isVerified.toString() != '1';

/// Shown next to a driver whose documents the admin has not verified yet.
class DocumentsPendingLabel extends StatelessWidget {
  final dynamic isVerified;

  const DocumentsPendingLabel(this.isVerified, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!documentsPending(isVerified)) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.amber.shade100,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.amber.shade800),
      ),
      child: Text(
        documentsPendingText,
        style: TextStyle(
            color: Colors.brown.shade800,
            fontSize: 12,
            fontWeight: FontWeight.w600),
      ),
    );
  }
}
