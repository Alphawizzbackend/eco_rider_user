import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Api services/api_services/apiBasehelper.dart';
import '../../Api services/api_services/apiStrings.dart';
import '../../Helper/Colors.dart';
import '../../Helper/extension.dart';
import '../../Helper/responsive.dart';
import '../../Helper/loadingwidget.dart';
import '../../Model/GetTransactionModel.dart';
import '../auth/custumScreen.dart';

class PaymentTransaction extends StatefulWidget {
  const PaymentTransaction({Key? key}) : super(key: key);

  @override
  State<PaymentTransaction> createState() => _PaymentTransactionState();
}

class _PaymentTransactionState extends State<PaymentTransaction> with SafeSetState {
  bool isLoading = false;
  List<TransactionData>? paymentList;

  @override
  void initState() {
    super.initState();
    getPaymentTransaction();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Stack(
          children: [
            customdecorationFORScr(context, "Payment"),
            Container(
              margin: EdgeInsets.only(
                top: MediaQuery.of(context).size.height * 0.10,
              ),
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: isLoading
                  ? SizedBox(
                      height: (Responsive.height(context) - Responsive.cardTop(context, OverlayCardType.secondary)) * 0.75,
                      child: Center(child: LoadingWidget2(context)),
                    )
                  : paymentList == null || paymentList!.isEmpty
                      ? SizedBox(
                          height: (Responsive.height(context) - Responsive.cardTop(context, OverlayCardType.secondary)) * 0.85,
                          child: const Center(
                            child: Text(
                              'Payment History Not Found',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                          shrinkWrap: true,
                          itemCount: paymentList!.length,
                          itemBuilder: (context, index) {
                            return _buildTransactionCard(
                                context, paymentList![index]);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionCard(BuildContext context, TransactionData item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.primary, width: 1),
      ),
      child: Column(
        children: [
          _buildRow("Booking Id", item.bookingId ?? "-"),
          const SizedBox(height: 8),
          _isValidTransactionId(item.transactionId)
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _buildRow("Payment Id", item.transactionId.toString()),
                )
              : const SizedBox(),
          // _buildRow("Payment Id", item.transactionId ?? "-"),
          _buildRow("Payment Type", item.paymentMode ?? "-"),
          const SizedBox(height: 8),
          _buildRow("Amount", "₹ ${item.amount ?? "-"}"),
          const SizedBox(height: 8),
          _buildRow("Date", _formatDate(item.createdAt)),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110, // fixed label width — consistent alignment
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.tabtextColor,
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(width: 8),
        const Text(
          ":",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.tabtextColor,
            fontSize: 14,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: AppColors.tabtextColor,
              fontSize: 14,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.left,
          ),
        ),
      ],
    );
  }

  // Same date format as in the wallet history.
  String _formatDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '-';
    try {
      return DateFormat('dd/MM/yy hh:mm a').format(DateTime.parse(raw.trim()));
    } catch (_) {
      return raw;
    }
  }

  bool _isValidTransactionId(dynamic transactionId) {
    if (transactionId == null) return false;
    
    final id = transactionId.toString().trim();
    
    if (id.isEmpty) return false;
    if (id == "0" || id == "0.00") return false;
    if (id.toLowerCase() == "null") return false;
    
    return true;
  }

  Future<void> getPaymentTransaction() async {
    setState(() => isLoading = true);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? userId = prefs.getString('userId');

    final param = {'user_id': userId.toString()};

    apiBaseHelper.postAPICall(paymneturl, param).then((getData) {
      if (getData['status'] == true) {
        final transactionModel = GetTransactionModel.fromJson(getData);
        setState(() {
          paymentList = transactionModel.data ?? [];
          isLoading = false;
        });
      } else {
        setState(() {
          paymentList = [];
          isLoading = false;
        });
      }
    }).catchError((error) {
      setState(() {
        paymentList = [];
        isLoading = false;
      });
    });
  }
}
