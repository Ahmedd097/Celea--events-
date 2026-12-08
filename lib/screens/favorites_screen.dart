import 'package:material_ui/material_ui.dart';
import '../models/service.dart';
import '../widgets/service_image.dart';
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key, required this.services, required this.toggle});
  final List<Service> services;
  final void Function(Service) toggle;
  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}
class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  Widget build(BuildContext context) {
    final items = widget.services.where((s) => s.favorite).toList();
    return Scaffold(appBar: AppBar(title: const Text('Mes favoris')), body: items.isEmpty ? const Center(child: Text('Aucun favori')) : ListView.builder(itemCount: items.length, itemBuilder: (_, i) { final s = items[i]; return Card(child: ListTile(leading: SizedBox(width: 65, height: 55, child: ServiceImage(service: s)), title: Text(s.name), subtitle: Text('${s.price} TND'), trailing: IconButton(tooltip: 'Retirer des favoris', icon: const Icon(Icons.favorite), onPressed: () { widget.toggle(s); setState(() {}); }))); }));
  }
}
