import 'package:flutter/material.dart';

import 'Colors.dart';

void customSnackbar(BuildContext context, String msg) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.fixed,
      backgroundColor: Colors.transparent,
      elevation: 0,
      padding: EdgeInsets.zero,
      content: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Row(
          children: [
            const Icon(Icons.info,
                color: AppColors.whiteTemp),
            const SizedBox(width: 8.0),
            Expanded(
              child: Text(
                msg,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: AppColors.whiteTemp),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
