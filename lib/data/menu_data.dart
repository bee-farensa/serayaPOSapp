// data/menu_data.dart
import '../models/menu_model.dart';
import '../models/transaction_model.dart';

class MenuData {
  static List<MenuItem> menus = [
    MenuItem(id: '1', name: 'Espresso', price: 15000, category: 'Coffee'),
    MenuItem(id: '2', name: 'Cappuccino', price: 22000, category: 'Coffee'),
    MenuItem(id: '3', name: 'Latte', price: 25000, category: 'Coffee'),
    MenuItem(id: '4', name: 'Americano', price: 18000, category: 'Coffee'),
    MenuItem(id: '5', name: 'Croissant', price: 20000, category: 'Food'),
    MenuItem(id: '6', name: 'Sandwich', price: 35000, category: 'Food'),
  ];

  static List<CartItem> cart = [];

  static List<Transaction> transactions = [];
}
