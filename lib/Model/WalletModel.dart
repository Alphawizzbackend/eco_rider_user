class WalletModel {
  bool? status;
  String? message;
  String? amount;
  List<WalletTransaction>? transactions;

  WalletModel({this.status, this.message, this.amount, this.transactions});

  factory WalletModel.fromJson(Map<String, dynamic> json) => WalletModel(
        status: json["status"],
        message: json["message"],
        amount: json["amount"]?.toString(),
        transactions: json["transactions"] != null
            ? List<WalletTransaction>.from(
                json["transactions"].map((x) => WalletTransaction.fromJson(x)))
            : [],
      );
}

class WalletTransaction {
  String? id;
  String? userId;
  String? transactionId;
  String? amount;
  String? createdAt;
  String? modifiedAt;
  String? sign;

  WalletTransaction({
    this.id,
    this.userId,
    this.transactionId,
    this.amount,
    this.createdAt,
    this.modifiedAt,
    this.sign,
  });

  factory WalletTransaction.fromJson(Map<String, dynamic> json) =>
      WalletTransaction(
        id: json["id"]?.toString(),
        userId: json["user_id"]?.toString(),
        transactionId: json["transaction_id"]?.toString(),
        amount: json["amount"]?.toString(),
        createdAt: json["created_at"]?.toString(),
        modifiedAt: json["modified_at"]?.toString(),
        sign: json["sign"]?.toString(),
      );
}
