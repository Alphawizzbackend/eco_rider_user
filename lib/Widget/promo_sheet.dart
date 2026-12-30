import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../Helper/Colors.dart';
import '../Model/PromoCodeList.dart';

double _number(dynamic value) => double.tryParse('${value ?? ''}'.trim()) ?? 0;

String _amount(double value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toStringAsFixed(2);

/// "10% off" or "₹50 off".
String promoTitle(PromoData promo) {
  final amount = _amount(_number(promo.amount));
  return promo.type == 'Percentage' ? '$amount% off' : '₹$amount off';
}

/// The conditions the server checks, in words.
String promoConditions(PromoData promo) {
  final min = _number(promo.minOrderAmount);
  final max = _number(promo.maxOrderAmount);
  final end = DateTime.tryParse('${promo.enddate}');
  return [
    if (min > 0) 'For fares from ₹${_amount(min)}',
    if (promo.type == 'Percentage' && max > 0) 'up to ₹${_amount(max)}',
    if (end != null) 'Valid till ${DateFormat('dd/MM/yyyy').format(end)}',
  ].join(' • ').replaceFirst(' • up to', ' up to');
}

/// Why the code cannot be used for this fare, or null. The server decides in
/// the end; this only saves the customer a useless tap.
String? promoProblem(PromoData promo, double fare) {
  final min = _number(promo.minOrderAmount);
  final max = _number(promo.maxOrderAmount);
  if (min > fare) return 'Not for this fare: minimum ₹${_amount(min)}';
  if (promo.type == 'Percentage' && max > 0 && max < fare) {
    return 'Not for this fare: maximum ₹${_amount(max)}';
  }
  return null;
}

/// Lists the offers of this customer; completes with the chosen one.
Future<PromoData?> showPromoSheet(
    BuildContext context, List<PromoData> promos, double fare) {
  return showModalBottomSheet<PromoData>(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) => SafeArea(
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text('Offers for you',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                itemCount: promos.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) =>
                    _PromoCard(promo: promos[index], fare: fare),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.promo, required this.fare});

  final PromoData promo;
  final double fare;

  @override
  Widget build(BuildContext context) {
    final problem = promoProblem(promo, fare);
    final message = (promo.message ?? '').trim();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(promoTitle(promo),
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600)),
                Text(promo.promocode ?? '',
                    style: const TextStyle(
                        color: AppColors.primary, fontWeight: FontWeight.w600)),
                if (message.isNotEmpty)
                  Text(message, style: const TextStyle(fontSize: 13)),
                Text(problem ?? promoConditions(promo),
                    style: TextStyle(
                        fontSize: 12,
                        color: problem == null
                            ? AppColors.onSurfaceMuted
                            : AppColors.error)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed:
                problem == null ? () => Navigator.pop(context, promo) : null,
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }
}
