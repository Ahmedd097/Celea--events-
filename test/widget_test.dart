import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:celea_events/main.dart';
import 'package:celea_events/screens/add_service.dart';
import 'package:celea_events/models/service.dart';
import 'package:flutter/services.dart';
void main() {
  setUp(() { SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty(); });
  Future<void> start(WidgetTester t) async { await t.pumpWidget(const CeleaApp()); await t.pumpAndSettle(); }
  testWidgets('Catalogue et recherche', (t) async { await start(t); expect(find.text('5 prestations'), findsOneWidget); await t.enterText(find.byKey(const Key('search')), 'Brunch'); await t.pumpAndSettle(); expect(find.text('1 prestations'), findsOneWidget); });
  testWidgets('Filtre disponibilité', (t) async { await start(t); await t.tap(find.text('Indisponibles')); await t.pumpAndSettle(); expect(find.text('1 prestations'), findsOneWidget); });
  testWidgets('Validation et ajout', (t) async {
    final data = await rootBundle.load('assets/images/event_0.png');
    Service? result;
    await t.pumpWidget(MaterialApp(home: Builder(builder: (ctx) => Scaffold(body: TextButton(onPressed: () async { result = await Navigator.push<Service>(ctx, MaterialPageRoute(builder: (_) => AddService(pickImage: () async => data.buffer.asUint8List()))); }, child: const Text('Ouvrir'))))));
    await t.tap(find.text('Ouvrir')); await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('Enregistrer'), 200); await t.tap(find.text('Enregistrer')); await t.pumpAndSettle(); expect(result, isNull);
    await t.scrollUntilVisible(find.byKey(const Key('name')), -200); await t.enterText(find.byKey(const Key('name')), 'Test'); await t.enterText(find.byKey(const Key('price')), '120'); await t.enterText(find.byKey(const Key('description')), 'Décor test');
    await t.scrollUntilVisible(find.text('Choisir une image'), 200); await t.tap(find.text('Choisir une image')); await t.pumpAndSettle(); await t.scrollUntilVisible(find.text('Enregistrer'), 200); await t.tap(find.text('Enregistrer')); await t.pumpAndSettle(); expect(result?.name, 'Test');
  });
  testWidgets('Favori et gestes', (t) async { await start(t); await t.scrollUntilVisible(find.text('Brunch floral'), 150); final target = find.text('Brunch floral'); await t.tap(target); await t.pump(const Duration(milliseconds: 50)); await t.tap(target); await t.pumpAndSettle(); expect(find.text('Ajouté aux favoris'), findsOneWidget); await t.longPress(target); await t.pumpAndSettle(); expect(find.text('Modifier'), findsWidgets); });
  testWidgets('Modification et suppression', (t) async { await start(t); await t.scrollUntilVisible(find.text('Brunch floral'), 150); await t.longPress(find.text('Brunch floral')); await t.pumpAndSettle(); await t.tap(find.text('Modifier').last); await t.pumpAndSettle(); await t.enterText(find.byKey(const Key('name')), 'Brunch modifié'); await t.scrollUntilVisible(find.text('Enregistrer'), 200); await t.tap(find.text('Enregistrer')); await t.pumpAndSettle(); await t.scrollUntilVisible(find.text('Brunch modifié'), 150); await t.longPress(find.text('Brunch modifié')); await t.pumpAndSettle(); await t.tap(find.text('Supprimer').last); await t.pumpAndSettle(); await t.tap(find.text('Confirmer')); await t.pumpAndSettle(); expect(find.text('4 prestations'), findsOneWidget); });
}
