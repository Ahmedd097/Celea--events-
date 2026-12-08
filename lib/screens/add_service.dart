import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import '../models/service.dart';
class AddService extends StatefulWidget {
  const AddService({super.key, this.service, this.pickImage});
  final Service? service;
  final Future<Uint8List?> Function()? pickImage;
  @override
  State<AddService> createState() => _AddServiceState();
}
class _AddServiceState extends State<AddService> {
  final form = GlobalKey<FormState>();
  late TextEditingController name, price, description;
  late String category, asset;
  late bool available;
  Uint8List? bytes;
  // Initialiser les champs une seule fois, y compris en modification.
  @override
  void initState() {
    super.initState();
    final s = widget.service;
    name = TextEditingController(text: s?.name ?? '');
    price = TextEditingController(text: s?.price.toString() ?? '');
    description = TextEditingController(text: s?.description ?? '');
    category = s?.category ?? categories.first;
    available = s?.available ?? true; asset = s?.asset ?? ''; bytes = s?.bytes;
  }
  @override
  void dispose() { name.dispose(); price.dispose(); description.dispose(); super.dispose(); }
  Future<void> chooseImage() async {
    try {
      final data = widget.pickImage != null ? await widget.pickImage!() : await (await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600))?.readAsBytes();
      if (mounted && data != null) setState(() => bytes = data);
    } catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Impossible de lire cette image.'))); }
  }
  void save() {
    if (!form.currentState!.validate()) return;
    if (bytes == null && asset.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Choisissez une image.'))); return; }
    // Retourner l'objet complet au catalogue.
    Navigator.pop(context, Service(name: name.text.trim(), price: double.parse(price.text.replaceAll(',', '.')), description: description.text.trim(), category: category, asset: asset, bytes: bytes, available: available, favorite: widget.service?.favorite ?? false));
  }
  String? requiredText(String? v) => v == null || v.trim().isEmpty ? 'Champ obligatoire' : null;
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(widget.service == null ? 'Ajouter une prestation' : 'Modifier la prestation')),
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 650), child: Form(key: form, child: ListView(padding: const EdgeInsets.all(20), children: [
      TextFormField(key: const Key('name'), controller: name, decoration: const InputDecoration(labelText: 'Nom'), validator: requiredText), const SizedBox(height: 12),
      TextFormField(key: const Key('price'), controller: price, decoration: const InputDecoration(labelText: 'Prix (TND)'), keyboardType: const TextInputType.numberWithOptions(decimal: true), validator: (v) { final n = double.tryParse((v ?? '').replaceAll(',', '.')); return n == null || !n.isFinite || n <= 0 ? 'Prix positif obligatoire' : null; }), const SizedBox(height: 12),
      TextFormField(key: const Key('description'), controller: description, decoration: const InputDecoration(labelText: 'Description'), maxLines: 3, validator: requiredText),
      const Padding(padding: EdgeInsets.only(top: 16), child: Text('Catégorie', style: TextStyle(fontWeight: FontWeight.bold))),
      RadioGroup<String>(groupValue: category, onChanged: (v) { if (v != null) setState(() => category = v); }, child: Column(children: categories.map((c) => RadioListTile<String>(title: Text(c), value: c)).toList())),
      CheckboxListTile(title: const Text('Disponible'), value: available, onChanged: (v) => setState(() => available = v ?? false)),
      if (bytes != null || asset.isNotEmpty) SizedBox(height: 180, child: bytes != null ? Image.memory(bytes!, fit: BoxFit.contain) : Image.asset(asset, fit: BoxFit.contain)),
      TextButton.icon(onPressed: chooseImage, icon: const Icon(Icons.photo_library), label: const Text('Choisir une image')),
      ElevatedButton(onPressed: save, child: const Text('Enregistrer')), TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
    ])))));
}
