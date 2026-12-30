import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Api services/api_services/apiBasehelper.dart';
import '../../Api services/api_services/apiStrings.dart';
import '../../Helper/Colors.dart';
import '../../Helper/extension.dart';
import '../../Helper/responsive.dart';
import '../../Helper/loadingwidget.dart';
import '../../Model/WalletModel.dart';
import '../auth/custumScreen.dart';

class WalletTransactionScreen extends StatefulWidget {
  const WalletTransactionScreen({Key? key}) : super(key: key);

  @override
  State<WalletTransactionScreen> createState() =>
      _WalletTransactionScreenState();
}

class _WalletTransactionScreenState extends State<WalletTransactionScreen>
    with SafeSetState {
  bool isLoading = false;
  String? walletBalance;
  List<WalletTransaction> transactionList = [];

  @override
  void initState() {
    super.initState();
    fetchWalletData();
  }

  Future<void> fetchWalletData() async {
    setState(() => isLoading = true);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? userId = prefs.getString('userId');

    final Uri url =
        Uri.parse('$getWalletBaseUrl${userId ?? ''}');

    apiBaseHelper.getAPICall(url).then((getData) {
      if (getData['status'] == true) {
        final model = WalletModel.fromJson(getData);
        setState(() {
          walletBalance = model.amount;
          transactionList = model.transactions ?? [];
          isLoading = false;
        });
      } else {
        setState(() {
          walletBalance = '0';
          transactionList = [];
          isLoading = false;
        });
      }
    }).catchError((error) {
      setState(() {
        walletBalance = '0';
        transactionList = [];
        isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Stack(
          children: [
            customdecorationFORScr(context, "Wallet"),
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
                  : Column(
                      children: [
                        // ── Wallet Balance Card ──
                        Container(
                          margin: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                          padding: const EdgeInsets.symmetric(
                              vertical: 20, horizontal: 20),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                AppColors.primary,
                                AppColors.secondary,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.35),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.account_balance_wallet_rounded,
                                  color: Colors.white,
                                  size: 30,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                  child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Total Wallet Balance",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "\u20B9 ${walletBalance ?? '0'}",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              )),
                            ],
                          ),
                        ),

                        // ── Transaction History Header ──
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 4),
                          child: Row(
                            children: const [
                              Text(
                                "Transaction History",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.tabtextColor,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // ── Transaction List ──
                        Expanded(
                          child: transactionList.isEmpty
                              ? const Center(
                                  child: Text(
                                    'No Transactions Found',
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: Colors.grey,
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  padding: const EdgeInsets.fromLTRB(
                                      16, 8, 16, 16),
                                  itemCount: transactionList.length,
                                  itemBuilder: (context, index) {
                                    return _buildTransactionCard(
                                        transactionList[index]);
                                  },
                                ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isValidAmount(dynamic amount) {
    if (amount == null) return false;
    final a = amount.toString().trim();
    if (a.isEmpty || a == 'null') return false;
    if (a == '0' || a == '0.00') return false;
    return true;
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '-';
    try {
      final dt = DateTime.parse(raw.trim());
      return DateFormat('dd/MM/yy hh:mm a').format(dt);
    } catch (_) {
      return raw;
    }
  }

  Widget _buildTransactionCard(WalletTransaction item) {
    final bool isCredit = (item.sign ?? '+') == '+';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.primary, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Sign icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isCredit
                  ? Colors.green.withOpacity(0.12)
                  : Colors.red.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCredit ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
              color: isCredit ? Colors.green : Colors.red,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),

          // Transaction info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.transactionId ?? '-',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.tabtextColor,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  _formatDate(item.createdAt),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Amount
          if (_isValidAmount(item.amount))
            Text(
              "${isCredit ? '+' : '-'} ₹ ${item.amount}",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isCredit ? Colors.green : Colors.red,
              ),
            ),
        ],
      ),
    );
  }
}
