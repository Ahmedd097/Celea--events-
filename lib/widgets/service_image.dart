import 'package:material_ui/material_ui.dart';
import '../models/service.dart';
class ServiceImage extends StatelessWidget {
  const ServiceImage({super.key, required this.service});
  final Service service;
  @override
  Widget build(BuildContext context) {
    // Les octets fonctionnent aussi sur Chrome, sans dart:io.
    return service.bytes != null
      ? Image.memory(service.bytes!, fit: BoxFit.cover, width: double.infinity,
          semanticLabel: service.name, errorBuilder: (_, _, _) => const Icon(Icons.broken_image))
      : Image.asset(service.asset, fit: BoxFit.cover, width: double.infinity,
          semanticLabel: service.name, errorBuilder: (_, _, _) => const Icon(Icons.broken_image));
  }
}
