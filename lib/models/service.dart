import 'dart:convert';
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
  // Conversion en JSON : les octets de l'image deviennent du texte Base64.
  Map<String, dynamic> toJson() => {
    'name': name, 'price': price, 'description': description,
    'category': category, 'asset': asset, 'available': available,
    'favorite': favorite, 'bytes': bytes == null ? null : base64Encode(bytes!),
  };
  factory Service.fromJson(Map<String, dynamic> json) => Service(
    name: json['name'] as String, price: (json['price'] as num).toDouble(),
    description: json['description'] as String, category: json['category'] as String,
    asset: json['asset'] as String, available: json['available'] as bool,
    favorite: json['favorite'] as bool,
    bytes: json['bytes'] == null ? null : base64Decode(json['bytes'] as String),
  );
}
