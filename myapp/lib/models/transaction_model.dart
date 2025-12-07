enum TransactionType { income, expense }

class Transaction {
  final String id;
  final String userId;
  final String title;
  final double amount;
  final TransactionType type;
  final String category;
  final String? description;
  final DateTime date;
  final DateTime createdAt;

  Transaction({
    required this.id,
    required this.userId,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    this.description,
    required this.date,
    required this.createdAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    try {
      print('DEBUG Transaction.fromJson: Parsing transaction: $json');
      
      final transaction = Transaction(
        id: json['id'].toString(),
        userId: json['user_id'].toString(),
        title: json['title'],
        amount: double.parse(json['amount'].toString()),
        type: json['type'] == 'income' ? TransactionType.income : TransactionType.expense,
        category: json['category'],
        date: DateTime.parse(json['date']),
        description: json['description'],
        createdAt: DateTime.parse(json['created_at']),
      );
      
      print('DEBUG Transaction.fromJson: Successfully parsed transaction: ${transaction.title}');
      return transaction;
    } catch (e) {
      print('DEBUG Transaction.fromJson: ERROR parsing transaction: $e');
      print('DEBUG Transaction.fromJson: JSON data: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'amount': amount,
      'type': type == TransactionType.income ? 'income' : 'expense',
      'category': category,
      'date': date.toIso8601String().split('T')[0],
      'description': description,
    };
  }

  Transaction copyWith({
    String? id,
    String? userId,
    String? title,
    double? amount,
    TransactionType? type,
    String? category,
    String? description,
    DateTime? date,
    DateTime? createdAt,
  }) {
    return Transaction(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      description: description ?? this.description,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
