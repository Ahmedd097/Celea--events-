import 'package:material_ui/material_ui.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({super.key, required this.favorites, required this.add});
  final VoidCallback favorites, add;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 230,
    child: Material(
      color: const Color(0xFFF4DFE4),
      child: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'CÉLÉA\nE V E N T S',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 24,
                  color: Color(0xFF382A2A),
                ),
              ),
            ),
            const ListTile(
              leading: Icon(Icons.grid_view),
              title: Text('Catalogue'),
              selected: true,
            ),
            ListTile(
              leading: const Icon(Icons.favorite_border),
              title: const Text('Favoris'),
              onTap: favorites,
            ),
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('Ajouter'),
              onTap: add,
            ),
          ],
        ),
      ),
    ),
  );
}
