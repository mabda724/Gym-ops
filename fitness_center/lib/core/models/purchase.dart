class Purchase {
  final String id;
  final String memberId;
  final String memberName;
  final String itemName;
  final String category;
  final double amount;
  final int quantity;
  final String branch;
  final String purchasedAt;
  final String paymentMethod;
  final String barcode;
  final String sellerName;
  final String purchaseTime;

  Purchase({
    required this.id,
    this.memberId = '',
    this.memberName = '',
    required this.itemName,
    this.category = 'Other',
    this.amount = 0,
    this.quantity = 1,
    this.branch = '',
    this.purchasedAt = '',
    this.paymentMethod = 'cash',
    this.barcode = '',
    this.sellerName = '',
    this.purchaseTime = '',
  });

  factory Purchase.fromJson(Map<String, dynamic> json) => Purchase(
    id: json['id'] ?? '',
    memberId: json['member_id'] ?? '',
    memberName: json['member_name'] ?? '',
    itemName: json['item_name'] ?? '',
    category: json['category'] ?? 'Other',
    amount: (json['amount'] ?? 0).toDouble(),
    quantity: json['quantity'] ?? 1,
    branch: json['branch'] ?? '',
    purchasedAt: json['purchased_at'] ?? '',
    paymentMethod: json['payment_method'] ?? 'cash',
    barcode: json['barcode'] ?? '',
    sellerName: json['seller_name'] ?? '',
    purchaseTime: json['purchase_time'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'member_id': memberId,
    'member_name': memberName,
    'item_name': itemName,
    'category': category,
    'amount': amount,
    'quantity': quantity,
    'branch': branch,
    'purchased_at': purchasedAt,
    'payment_method': paymentMethod,
    'barcode': barcode,
    'seller_name': sellerName,
    'purchase_time': purchaseTime,
  };
}
