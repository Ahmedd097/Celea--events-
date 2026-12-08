import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/service.dart';
import '../widgets/service_image.dart';
// Les contacts sont désactivés par défaut : aucun destinataire réel.
const demoPhone = String.fromEnvironment('DEMO_PHONE');
const demoInstagram = String.fromEnvironment('DEMO_INSTAGRAM');
class ServiceDetails extends StatefulWidget {
  const ServiceDetails({super.key, required this.service, required this.toggle});
  final Service service;
  final VoidCallback toggle;
  @override
  State<ServiceDetails> createState() => _ServiceDetailsState();
}
class _ServiceDetailsState extends State<ServiceDetails> {
  Future<void> launch(Uri? uri) async {
    try { if (uri == null || !await launchUrl(uri, mode: LaunchMode.externalApplication)) throw Exception(); }
    catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Contact de démonstration non configuré ou application indisponible.'))); }
  }
  @override
  Widget build(BuildContext context) {
    final s = widget.service;
    return Scaffold(appBar: AppBar(title: const Text('La prestation'), actions: [IconButton(tooltip: 'Modifier', onPressed: () => Navigator.pop(context, 'edit'), icon: const Icon(Icons.edit)), IconButton(tooltip: 'Supprimer', onPressed: () => Navigator.pop(context, 'delete'), icon: const Icon(Icons.delete_outline))]), body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 850), child: ListView(padding: const EdgeInsets.all(24), children: [
      ClipRRect(borderRadius: BorderRadius.circular(24), child: AspectRatio(aspectRatio: 16/9, child: ServiceImage(service: s))),
      const SizedBox(height: 20), Text(s.category, style: const TextStyle(color: Color(0xFF79545B))),
      Row(children: [Expanded(child: Text(s.name, style: Theme.of(context).textTheme.headlineMedium)), IconButton(tooltip: 'Favori', onPressed: () { widget.toggle(); setState(() {}); }, icon: Icon(s.favorite ? Icons.favorite : Icons.favorite_border))]),
      Text('${s.price.toStringAsFixed(2)} TND', style: Theme.of(context).textTheme.titleLarge), Text(s.available ? 'Disponible' : 'Indisponible'), const SizedBox(height: 16), Text(s.description), const SizedBox(height: 24),
      ElevatedButton.icon(onPressed: s.available ? () => launch(demoPhone.isEmpty ? null : Uri.https('wa.me', '/$demoPhone', {'text': 'Bonjour, je souhaite réserver ${s.name}.'})) : null, icon: const Icon(Icons.chat), label: const Text('Réserver sur WhatsApp')),
      TextButton.icon(onPressed: () => launch(demoInstagram.isEmpty ? null : Uri.https('www.instagram.com', '/$demoInstagram/')), icon: const Icon(Icons.camera_alt), label: const Text('Instagram')),
      TextButton.icon(onPressed: () => launch(demoPhone.isEmpty ? null : Uri(scheme: 'tel', path: '+$demoPhone')), icon: const Icon(Icons.phone), label: const Text('Appeler')),
      const Text('Mode démonstration : aucune commande envoyée automatiquement.'),
    ]))));
  }
}
