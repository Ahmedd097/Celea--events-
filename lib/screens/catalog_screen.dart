import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:material_ui/material_ui.dart';
import '../models/service.dart';
import '../widgets/service_card.dart';
import '../widgets/sidebar.dart';
import 'add_service.dart';
import 'service_details.dart';
import 'favorites_screen.dart';
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}
class _CatalogScreenState extends State<CatalogScreen> {
  final services = List.generate(5, (i) => Service(name: ['Brunch floral', 'Douceurs personnalisées', 'Bienvenue bébé', 'Anniversaire enchanté', 'Réception élégante'][i], price: [450.0, 85.0, 320.0, 280.0, 650.0][i], description: 'Une composition raffinée et personnalisable pour vos moments précieux. Tarif indicatif de démonstration.', category: categories[i], asset: 'assets/images/event_$i.png', available: i != 4));
  final storage = SharedPreferencesAsync();
  bool loading = true;
  Future<void> pendingSave = Future<void>.value();
  @override
  void initState() {
    super.initState();
    loadServices();
  }
  // Restaure les prestations avant de permettre les modifications.
  Future<void> loadServices() async {
    try {
      final raw = await storage.getString('celea_services_v1');
      if (!mounted) return;
      if (raw != null) {
        final restored = (jsonDecode(raw) as List).map((item) => Service.fromJson(Map<String, dynamic>.from(item as Map))).toList();
        setState(() { services.clear(); services.addAll(restored); });
      }
    } catch (_) {
      if (mounted) notify('Impossible de charger les données locales.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }
  // Les sauvegardes sont ordonnées pour éviter les écritures concurrentes.
  Future<void> saveServices() {
    final snapshot = jsonEncode(services.map((s) => s.toJson()).toList());
    pendingSave = pendingSave.then((_) async {
      try {
        await storage.setString('celea_services_v1', snapshot);
      } catch (_) {
        if (mounted) notify('Sauvegarde locale impossible : espace insuffisant ou stockage indisponible.');
      }
    });
    return pendingSave;
  }
  String query = '', category = 'Tout', availability = 'Toutes';
  void notify(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  void toggle(Service s) { setState(() => s.favorite = !s.favorite); saveServices(); notify(s.favorite ? 'Ajouté aux favoris' : 'Retiré des favoris'); }
  Future<void> edit([Service? s]) async {
    final result = await Navigator.push<Service>(context, MaterialPageRoute(builder: (_) => AddService(service: s)));
    if (!mounted || result == null) return;
    setState(() { if (s == null) { services.add(result); } else { services[services.indexOf(s)] = result; } });
    await saveServices();
    if (mounted) notify('Prestation enregistrée');
  }
  Future<void> remove(Service s) async {
    final confirmed = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text('Supprimer la prestation ?'), content: Text(s.name), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')), ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirmer'))]));
    if (!mounted || confirmed != true) return;
    setState(() => services.remove(s)); await saveServices(); if (mounted) notify('Prestation supprimée');
  }
  Future<void> open(Service s) async {
    final action = await Navigator.push<String>(context, MaterialPageRoute(builder: (_) => ServiceDetails(service: s, toggle: () => toggle(s))));
    if (!mounted) return;
    if (action == 'edit') await edit(s);
    if (action == 'delete') await remove(s);
  }
  void favorites() => Navigator.push(context, MaterialPageRoute(builder: (_) => FavoritesScreen(services: services, toggle: toggle)));
  @override
  Widget build(BuildContext context) {
    if (loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    // Les filtres produisent une nouvelle liste sans modifier les données.
    final visible = services.where((s) => '${s.name} ${s.category}'.toLowerCase().contains(query.toLowerCase()) && (category == 'Tout' || category == s.category) && (availability == 'Toutes' || s.available == (availability == 'Disponibles'))).toList();
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return Scaffold(appBar: AppBar(title: const Text('Céléa Events'), actions: [IconButton(tooltip: 'Favoris', onPressed: favorites, icon: const Icon(Icons.favorite_border)), IconButton(tooltip: 'Ajouter', onPressed: () => edit(), icon: const Icon(Icons.add))]),
      drawer: wide ? null : Drawer(child: Sidebar(favorites: () { Navigator.pop(context); favorites(); }, add: () { Navigator.pop(context); edit(); })),
      body: Row(children: [if (wide) Sidebar(favorites: favorites, add: () => edit()), Expanded(child: CustomScrollView(slivers: [
        SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: double.infinity, padding: const EdgeInsets.all(24), decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), gradient: const LinearGradient(colors: [Color(0xFFF4DFE4), Color(0xFFFFF9F5)]), border: Border.all(color: const Color(0xFFC6A574))), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('C É L É A  •  É V É N E M E N T S', style: TextStyle(color: Color(0xFF79545B), letterSpacing: 1)), SizedBox(height: 12), Text('L’art de célébrer vos instants précieux', style: TextStyle(fontFamily: 'serif', fontSize: 32, color: Color(0xFF382A2A))), SizedBox(height: 8), Text('Des décors imaginés pour vos plus beaux souvenirs.')])),
          const SizedBox(height: 20), TextField(key: const Key('search'), onChanged: (v) => setState(() => query = v), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Rechercher une prestation')),
          const SizedBox(height: 12), Wrap(spacing: 8, runSpacing: 4, children: ['Tout', ...categories].map((c) => ChoiceChip(label: Text(c), selected: category == c, onSelected: (_) => setState(() => category = c))).toList()),
          Wrap(spacing: 8, children: ['Toutes', 'Disponibles', 'Indisponibles'].map((a) => ChoiceChip(label: Text(a), selected: availability == a, onSelected: (_) => setState(() => availability = a))).toList()),
          const SizedBox(height: 12), Text('${visible.length} prestations', style: Theme.of(context).textTheme.titleMedium),
        ]))),
        if (visible.isEmpty) const SliverToBoxAdapter(child: Center(child: Text('Aucune prestation'))),
        SliverPadding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), sliver: SliverGrid(delegate: SliverChildBuilderDelegate((_, i) { final s = visible[i]; return ServiceCard(service: s, open: () => open(s), toggle: () => toggle(s), edit: () => edit(s), remove: () => remove(s)); }, childCount: visible.length), gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 360, mainAxisExtent: 350, crossAxisSpacing: 12, mainAxisSpacing: 12))),
      ]))]));
  }
}
