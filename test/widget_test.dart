import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:celea_events/main.dart';
import 'package:celea_events/screens/add_service.dart';
import 'package:celea_events/models/service.dart';
import 'package:flutter/services.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });
  Future<void> start(WidgetTester t) async {
    await t.pumpWidget(const CeleaApp());
    await t.pumpAndSettle();
  }

  Finder pageScroll<T extends Widget>() => find
      .descendant(of: find.byType(T), matching: find.byType(Scrollable))
      .first;
  testWidgets('Catalogue et recherche', (t) async {
    await start(t);
    expect(find.text('5 prestations'), findsOneWidget);
    await t.enterText(find.byKey(const Key('search')), 'Brunch');
    await t.pumpAndSettle();
    expect(find.text('1 prestations'), findsOneWidget);
  });
  testWidgets('Filtre disponibilité', (t) async {
    await start(t);
    await t.tap(find.text('Indisponibles'));
    await t.pumpAndSettle();
    expect(find.text('1 prestations'), findsOneWidget);
  });
  testWidgets('Navigation latérale en mode large', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(1100, 800);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await start(t);

    await t.tap(find.text('Favoris'));
    await t.pumpAndSettle();
    expect(find.text('Aucun favori'), findsOneWidget);

    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.text('Ajouter'));
    await t.pumpAndSettle();
    expect(find.text('Ajouter une prestation'), findsOneWidget);
  });
  testWidgets('Validation et ajout', (t) async {
    final data = await rootBundle.load('assets/images/event_0.png');
    Service? result;
    await t.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (ctx) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await Navigator.push<Service>(
                  ctx,
                  MaterialPageRoute(
                    builder: (_) => AddService(
                      pickImage: () async => data.buffer.asUint8List(),
                    ),
                  ),
                );
              },
              child: const Text('Ouvrir'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('Ouvrir'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.text('Enregistrer'),
      200,
      scrollable: pageScroll<ListView>(),
    );
    await t.tap(find.text('Enregistrer'));
    await t.pumpAndSettle();
    expect(result, isNull);
    await t.scrollUntilVisible(
      find.byKey(const Key('name')),
      -200,
      scrollable: pageScroll<ListView>(),
    );
    await t.enterText(find.byKey(const Key('name')), 'Test');
    await t.enterText(find.byKey(const Key('price')), '120');
    await t.enterText(find.byKey(const Key('description')), 'Décor test');
    await t.scrollUntilVisible(
      find.text('Choisir une image'),
      200,
      scrollable: pageScroll<ListView>(),
    );
    await t.tap(find.text('Choisir une image'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.text('Enregistrer'),
      200,
      scrollable: pageScroll<ListView>(),
    );
    await t.tap(find.text('Enregistrer'));
    await t.pumpAndSettle();
    expect(result?.name, 'Test');
  });
  testWidgets('Favori et gestes', (t) async {
    await start(t);
    await t.scrollUntilVisible(
      find.text('Brunch floral').hitTestable(),
      150,
      scrollable: pageScroll<CustomScrollView>(),
    );
    await t.pumpAndSettle();
    final target = find.text('Brunch floral');
    await t.tap(target);
    await t.pump(const Duration(milliseconds: 50));
    await t.tap(target);
    await t.pumpAndSettle();
    expect(find.text('Ajouté aux favoris'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    await t.longPress(target);
    await t.pumpAndSettle();
    expect(find.text('Modifier'), findsWidgets);
    t.state<NavigatorState>(find.byType(Navigator)).pop();
    await t.pumpAndSettle();
    await t.tap(target);
    await t.pump(const Duration(milliseconds: 350));
    await t.pumpAndSettle();
    expect(find.text('La prestation'), findsOneWidget);
    final reserve = find.text('Réserver sur WhatsApp');
    await t.scrollUntilVisible(
      reserve.hitTestable(),
      180,
      scrollable: pageScroll<ListView>(),
    );
    await t.pumpAndSettle();
    await t.tap(reserve);
    await t.pumpAndSettle();
    expect(
      find.text(
        'Contact de démonstration non configuré ou application indisponible.',
      ),
      findsOneWidget,
    );
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Favoris'));
    await t.pumpAndSettle();
    expect(find.text('Mes favoris'), findsOneWidget);
    expect(find.text('Brunch floral'), findsOneWidget);
    await t.tap(find.byTooltip('Retirer des favoris'));
    await t.pumpAndSettle();
    expect(find.text('Aucun favori'), findsOneWidget);
  });
  testWidgets('Modification et suppression', (t) async {
    await start(t);
    await t.scrollUntilVisible(
      find.text('Brunch floral').hitTestable(),
      150,
      scrollable: pageScroll<CustomScrollView>(),
    );
    await t.pumpAndSettle();
    await t.longPress(find.text('Brunch floral'));
    await t.pumpAndSettle();
    await t.tap(find.text('Modifier').last);
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('name')), 'Brunch modifié');
    await t.scrollUntilVisible(
      find.text('Enregistrer'),
      200,
      scrollable: pageScroll<ListView>(),
    );
    await t.tap(find.text('Enregistrer'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.text('Brunch modifié').hitTestable(),
      150,
      scrollable: pageScroll<CustomScrollView>(),
    );
    await t.pumpAndSettle();
    await t.longPress(find.text('Brunch modifié'));
    await t.pumpAndSettle();
    await t.tap(find.text('Supprimer').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Confirmer'));
    await t.pumpAndSettle();
    await t.drag(pageScroll<CustomScrollView>(), const Offset(0, 700));
    await t.pumpAndSettle();
    expect(find.text('4 prestations'), findsOneWidget);
  });
}
