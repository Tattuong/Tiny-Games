class ShopCoinEvent {
  final int amount;
  final String messageKey;
  final int id;

  ShopCoinEvent({required this.amount, required this.messageKey, int? id})
      : id = id ?? DateTime.now().microsecondsSinceEpoch;
}

enum ShopPurchaseResult { success, insufficientCoins, alreadyOwned, notFound, error }
