import 'package:material_ui/material_ui.dart';
import '../models/service.dart';
import 'service_image.dart';
class ServiceCard extends StatelessWidget {
  const ServiceCard({super.key, required this.service, required this.open, required this.toggle, required this.edit, required this.remove});
  final Service service;
  final VoidCallback open, toggle, edit, remove;
  @override
  Widget build(BuildContext context) => Card(clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    child: InkWell(onTap: open, onDoubleTap: toggle, onLongPress: () async {
      // Le menu renvoie le choix de l'utilisateur.
      final choice = await showModalBottomSheet<String>(context: context, builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(title: const Text('Modifier'), onTap: () => Navigator.pop(ctx, 'edit')),
        ListTile(title: const Text('Supprimer'), onTap: () => Navigator.pop(ctx, 'delete')),
      ])));
      if (choice == 'edit') edit();
      if (choice == 'delete') remove();
    }, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Stack(fit: StackFit.expand, children: [ServiceImage(service: service),
        Positioned(top: 8, right: 8, child: Material(color: Colors.white, shape: const CircleBorder(), child: IconButton(tooltip: 'Favori', onPressed: toggle, icon: Icon(service.favorite ? Icons.favorite : Icons.favorite_border, color: const Color(0xFFB9828C)))))])),
      Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(service.category, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF79545B))),
        Text(service.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        Text('${service.price.toStringAsFixed(2)} TND'),
        Text(service.available ? 'Disponible' : 'Indisponible'),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [IconButton(tooltip: 'Modifier', onPressed: edit, icon: const Icon(Icons.edit_outlined)), IconButton(tooltip: 'Supprimer', onPressed: remove, icon: const Icon(Icons.delete_outline))])
      ]))])));
}
