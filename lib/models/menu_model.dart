class MenuItem {
  final String id; // Diubah dari int ke String
  final String name;
  final String category;
  final double price; // Gunakan double agar fleksibel (bisa 15000 atau 15000.5)

  MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
  });
}

class CartItem {
  final MenuItem menu;
  int quantity;

  CartItem({
    required this.menu,
    required this.quantity,
  });
}