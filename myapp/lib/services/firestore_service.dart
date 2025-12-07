import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product_model.dart';
import '../models/transaction_model_firebase.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _userId => _auth.currentUser?.uid;

  // ==================== PRODUCTS ====================

  // Add product
  Future<Map<String, dynamic>> addProduct(Product product) async {
    try {
      if (_userId == null) {
        return {'success': false, 'message': 'User not logged in'};
      }

      DocumentReference docRef = await _firestore.collection('products').add({
        'userId': _userId,
        'name': product.name,
        'price': product.price,
        'stock': product.stock,
        'category': product.category,
        'description': product.description,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return {
        'success': true,
        'message': 'Product added successfully',
        'productId': docRef.id,
      };
    } catch (e) {
      return {'success': false, 'message': 'Failed to add product: ${e.toString()}'};
    }
  }

  // Get all products for current user
  Stream<List<Product>> getProducts() {
    if (_userId == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('products')
        .where('userId', isEqualTo: _userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data();
        return Product(
          id: doc.id,
          userId: data['userId'],
          name: data['name'] ?? '',
          price: (data['price'] ?? 0).toDouble(),
          stock: data['stock'] ?? 0,
          category: data['category'] ?? '',
          description: data['description'],
        );
      }).toList();
    });
  }

  // Update product
  Future<Map<String, dynamic>> updateProduct(Product product) async {
    try {
      if (_userId == null) {
        return {'success': false, 'message': 'User not logged in'};
      }

      await _firestore.collection('products').doc(product.id).update({
        'name': product.name,
        'price': product.price,
        'stock': product.stock,
        'category': product.category,
        'description': product.description,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return {'success': true, 'message': 'Product updated successfully'};
    } catch (e) {
      return {'success': false, 'message': 'Failed to update product: ${e.toString()}'};
    }
  }

  // Delete product
  Future<Map<String, dynamic>> deleteProduct(String productId) async {
    try {
      if (_userId == null) {
        return {'success': false, 'message': 'User not logged in'};
      }

      await _firestore.collection('products').doc(productId).delete();

      return {'success': true, 'message': 'Product deleted successfully'};
    } catch (e) {
      return {'success': false, 'message': 'Failed to delete product: ${e.toString()}'};
    }
  }

  // ==================== TRANSACTIONS ====================

  // Add transaction
  Future<Map<String, dynamic>> addTransaction(TransactionModel transaction) async {
    try {
      if (_userId == null) {
        return {'success': false, 'message': 'User not logged in'};
      }

      DocumentReference docRef = await _firestore.collection('transactions').add({
        'userId': _userId,
        'type': transaction.type,
        'amount': transaction.amount,
        'category': transaction.category,
        'description': transaction.description,
        'date': Timestamp.fromDate(transaction.date),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return {
        'success': true,
        'message': 'Transaction added successfully',
        'transactionId': docRef.id,
      };
    } catch (e) {
      return {'success': false, 'message': 'Failed to add transaction: ${e.toString()}'};
    }
  }

  // Get all transactions for current user
  Stream<List<TransactionModel>> getTransactions() {
    if (_userId == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('transactions')
        .where('userId', isEqualTo: _userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data();
        return TransactionModel(
          id: doc.id,
          type: data['type'] ?? 'income',
          amount: (data['amount'] ?? 0).toDouble(),
          category: data['category'] ?? '',
          description: data['description'],
          date: (data['date'] as Timestamp).toDate(),
        );
      }).toList();
    });
  }

  // Get transactions by date range
  Stream<List<TransactionModel>> getTransactionsByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    if (_userId == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('transactions')
        .where('userId', isEqualTo: _userId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data();
        return TransactionModel(
          id: doc.id,
          type: data['type'] ?? 'income',
          amount: (data['amount'] ?? 0).toDouble(),
          category: data['category'] ?? '',
          description: data['description'],
          date: (data['date'] as Timestamp).toDate(),
        );
      }).toList();
    });
  }

  // Update transaction
  Future<Map<String, dynamic>> updateTransaction(TransactionModel transaction) async {
    try {
      if (_userId == null) {
        return {'success': false, 'message': 'User not logged in'};
      }

      await _firestore.collection('transactions').doc(transaction.id).update({
        'type': transaction.type,
        'amount': transaction.amount,
        'category': transaction.category,
        'description': transaction.description,
        'date': Timestamp.fromDate(transaction.date),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return {'success': true, 'message': 'Transaction updated successfully'};
    } catch (e) {
      return {'success': false, 'message': 'Failed to update transaction: ${e.toString()}'};
    }
  }

  // Delete transaction
  Future<Map<String, dynamic>> deleteTransaction(String transactionId) async {
    try {
      if (_userId == null) {
        return {'success': false, 'message': 'User not logged in'};
      }

      await _firestore.collection('transactions').doc(transactionId).delete();

      return {'success': true, 'message': 'Transaction deleted successfully'};
    } catch (e) {
      return {'success': false, 'message': 'Failed to delete transaction: ${e.toString()}'};
    }
  }

  // ==================== STATISTICS ====================

  // Get dashboard statistics
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      if (_userId == null) {
        return {'totalIncome': 0.0, 'totalExpense': 0.0, 'totalProducts': 0};
      }

      // Get transactions
      QuerySnapshot transactionSnapshot = await _firestore
          .collection('transactions')
          .where('userId', isEqualTo: _userId)
          .get();

      double totalIncome = 0;
      double totalExpense = 0;

      for (var doc in transactionSnapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        double amount = (data['amount'] ?? 0).toDouble();
        if (data['type'] == 'income') {
          totalIncome += amount;
        } else {
          totalExpense += amount;
        }
      }

      // Get products count
      QuerySnapshot productSnapshot = await _firestore
          .collection('products')
          .where('userId', isEqualTo: _userId)
          .get();

      return {
        'totalIncome': totalIncome,
        'totalExpense': totalExpense,
        'totalProducts': productSnapshot.docs.length,
      };
    } catch (e) {
      return {'totalIncome': 0.0, 'totalExpense': 0.0, 'totalProducts': 0};
    }
  }
}
