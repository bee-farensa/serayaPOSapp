// models/transaction_model.dart
import 'menu_model.dart';

class Transaction {
  final String id;
  final List<CartItem> items;
  final double totalPrice; // Ganti int ke double agar sinkron
  final DateTime dateTime;

  Transaction({
    required this.id,
    required this.items,
    required this.totalPrice,
    required this.dateTime,
  });

  String get formattedDate {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${dateTime.day} ${months[dateTime.month - 1]} ${dateTime.year}';
  }

  String get formattedTime {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}