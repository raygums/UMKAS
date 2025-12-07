class TransactionModel {
  final String? id;
  final String type; // 'income' or 'expense'
  final double amount;
  final String category;
  final String? description;
  final DateTime date;

  TransactionModel({
    this.id,
    required this.type,
    required this.amount,
    required this.category,
    this.description,
    required this.date,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'amount': amount,
      'category': category,
      'description': description,
      'date': date,
    };
  }

  // Create from Firestore document
  factory TransactionModel.fromMap(Map<String, dynamic> map, String id) {
    return TransactionModel(
      id: id,
      type: map['type'] ?? 'income',
      amount: (map['amount'] ?? 0).toDouble(),
      category: map['category'] ?? '',
      description: map['description'],
      date: map['date'] is DateTime ? map['date'] : DateTime.now(),
    );
  }

  TransactionModel copyWith({
    String? id,
    String? type,
    double? amount,
    String? category,
    String? description,
    DateTime? date,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      description: description ?? this.description,
      date: date ?? this.date,
    );
  }
}
