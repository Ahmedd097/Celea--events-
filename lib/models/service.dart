import 'dart:typed_data';

const categories = ['Brunch', 'Dragées & chocolats', 'Clinique', 'Anniversaire', 'Événement'];

// Un objet regroupe toutes les informations d'une prestation.
class Service {
  Service({required this.name, required this.price, required this.description,
    required this.category, required this.asset, this.bytes, this.available = true,
    this.favorite = false});
  final String name, description, category, asset;
  final double price;
  final Uint8List? bytes;
  final bool available;
  bool favorite;
}
