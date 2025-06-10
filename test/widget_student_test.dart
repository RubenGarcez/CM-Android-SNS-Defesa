import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:prjectcm/connectivity_module.dart';
import 'package:prjectcm/data/http_sns_datasource.dart';
import 'package:prjectcm/data/sqflite_sns_datasource.dart';
import 'package:prjectcm/location_module.dart';
import 'package:prjectcm/main.dart';
import 'package:prjectcm/models/hospital.dart';
import 'package:provider/provider.dart';
import 'package:testable_form_field/testable_form_field.dart';

import 'fake_connectivity_module.dart';
import 'fake_http_sns_datasource.dart';
import 'fake_location_module.dart';
import 'fake_sqflite_sns_datasource.dart';

void main() {
  runWidgetTests();
}

void runWidgetTests() {

  testWidgets('Test evaluation without date and time',
      (WidgetTester tester) async {

    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<HttpSnsDataSource>.value(value: FakeHttpSnsDataSource()),
        Provider<SqfliteSnsDataSource>.value(value: FakeSqfliteSnsDataSource()),
        Provider<LocationModule>.value(value: FakeLocationModule()),
        Provider<ConnectivityModule>.value(value: FakeConnectivityModule()),
      ],
      child: const MyApp(),
    ));

    // have to wait for async initializations
    await tester.pumpAndSettle(Duration(milliseconds: 200));

    var avaliacoesBottomBarItemFinder =
        find.byKey(Key('avaliacoes-bottom-bar-item'));
    expect(avaliacoesBottomBarItemFinder, findsOneWidget,
        reason:
            "Deveria existir um NavigationDestination com a key 'avaliacoes-bottom-bar-item'");
    await tester.tap(avaliacoesBottomBarItemFinder);
    await tester.pumpAndSettle();

    final Finder hospitalSelectionViewFinder =
        find.byKey(Key('evaluation-hospital-selection-field'));
    expect(hospitalSelectionViewFinder, findsOneWidget,
        reason:
            "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-hospital-selection-field'");
    expect(tester.widget(hospitalSelectionViewFinder),
        isA<TestableFormField<Hospital>>(),
        reason:
            "O widget com a key 'evaluation-hospital-selection-field' deveria ser um TestableFormField<Hospital>");
    TestableFormField<Hospital> hospitalSelectionFormField =
        tester.widget(hospitalSelectionViewFinder);

    final Finder ratingViewFinder = find.byKey(Key('evaluation-rating-field'));
    expect(ratingViewFinder, findsOneWidget,
        reason:
            "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-rating-field'");
    expect(tester.widget(ratingViewFinder), isA<TestableFormField<int>>(),
        reason:
            "O widget com a key 'evaluation-rating-field' deveria ser um TestableFormField<int>");
    TestableFormField<int> ratingFormField = tester.widget(ratingViewFinder);

    final Finder dateTimeViewFinder =
        find.byKey(Key('evaluation-datetime-field'));
    expect(dateTimeViewFinder, findsOneWidget,
        reason:
            "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-datetime-field'");
    expect(
        tester.widget(dateTimeViewFinder), isA<TestableFormField<DateTime>>(),
        reason:
            "O widget com a key 'evaluation-datetime-field' deveria ser um TestableFormField<DateTime>");
    TestableFormField<DateTime> dateTimeFormField =
        tester.widget(dateTimeViewFinder);

    final Finder commentViewFinder =
        find.byKey(Key('evaluation-comment-field'));
    expect(commentViewFinder, findsOneWidget,
        reason:
            "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-comment-field'");
    expect(tester.widget(commentViewFinder), isA<TestableFormField<String>>(),
        reason:
            "O widget com a key 'evaluation-comment-field' deveria ser um TestableFormField<String>");
    TestableFormField<String> commentFormField =
        tester.widget(commentViewFinder);

    // using "an hour ago" instead of current time since probably the form field will have its default value set to now
    final aHourAgo = DateTime.now().subtract(Duration(hours: 1));
    hospitalSelectionFormField.setValue(FakeHttpSnsDataSource().hospitals[0]);
    ratingFormField.setValue(4); // don't set the value for now
    //dateTimeFormField.setValue(aHourAgo);
    commentFormField.setValue("No comments");

    final Finder submitButtonViewFinder =
        find.byKey(Key('evaluation-form-submit-button'));
    expect(submitButtonViewFinder, findsOneWidget,
        reason:
            "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-form-submit-button'");
    await tester.tap(submitButtonViewFinder);
    await tester.pumpAndSettle();

    // it should show a text near the field explaining the error
    expect(find.textContaining('Preencha a avaliação'), findsOneWidget);

    // it should show a snackbar telling a field is missing
    expect(find.byType(SnackBar), findsOneWidget,
        reason: "Não deveria ser possivel submeter avaliação sem data e hora");

    dateTimeFormField.setValue(aHourAgo); // set the missing value now

    final Finder submitButtonViewFinder2 =
        find.byKey(Key('evaluation-form-submit-button'));
    expect(submitButtonViewFinder2, findsOneWidget,
        reason:
            "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-form-submit-button'");
    await tester.tap(submitButtonViewFinder2);
    await tester.pumpAndSettle();

    // go to list
    var listBottomBarItemFinder = find.byKey(Key('lista-bottom-bar-item'));
    expect(listBottomBarItemFinder, findsOneWidget);
    await tester.tap(listBottomBarItemFinder);
    await tester.pumpAndSettle();

    final Finder listViewFinder = find.byKey(Key('list-view'));
    expect(listViewFinder, findsOneWidget);
    final Finder listTilesFinder =
        find.descendant(of: listViewFinder, matching: find.byType(ListTile));
    final tiles = List.from(tester.widgetList<ListTile>(listTilesFinder));
    expect(tiles.length, 2);

    await tester.tap(listTilesFinder.first);
    await tester.pumpAndSettle();

    // find if the text 'hospital1' is present
    expect(find.text('hospital 1'), findsAtLeastNWidgets(1),
        reason:
            "Deveria existir pelo menos um Text com o texto 'hospital 1' (primeiro elemento da lista)");

    // find if the text with the current date is present
    final nowStr = DateFormat("dd/MM/yyyy HH:mm").format(aHourAgo);
    expect(find.text(nowStr), findsAtLeastNWidgets(1),
        reason:
            "Deveria existir pelo menos um Text com o texto '$nowStr' (data de uma das avaliações)");
  });

  testWidgets('Search Hospitals',
          (WidgetTester tester) async {

            await tester.pumpWidget(MultiProvider(
              providers: [
                Provider<HttpSnsDataSource>.value(value: FakeHttpSnsDataSource()),
                Provider<SqfliteSnsDataSource>.value(value: FakeSqfliteSnsDataSource()),
                Provider<LocationModule>.value(value: FakeLocationModule()),
                Provider<ConnectivityModule>.value(value: FakeConnectivityModule()),
              ],
              child: const MyApp(),
            ));
        // have to wait for async initializations
        await tester.pumpAndSettle(Duration(milliseconds: 200));

        //-----------------Go to List-----------------
        var listaBottomBarItemFinder =
        find.byKey(Key('lista-bottom-bar-item'));
        expect(listaBottomBarItemFinder, findsOneWidget,
            reason:
            "Deveria existir um NavigationDestination com a key 'lista-bottom-bar-item'");
        await tester.tap(listaBottomBarItemFinder);
        await tester.pumpAndSettle();

        //---------------------Check Hospitals in List---------------------------
        final Finder listViewFinder = find.byKey(Key('list-view'));
        expect(listViewFinder, findsOneWidget);
        final Finder listTilesFinder =
        find.descendant(of: listViewFinder, matching: find.byType(ListTile));
        final tiles = List.from(tester.widgetList<ListTile>(listTilesFinder));
        expect(tiles.length, 2);

        await tester.pumpAndSettle();

        //--------------------Find Search Bar and Enter Quote-----------------------
        var searchBarFinder = find.byKey(Key('search-bar'));
        expect(searchBarFinder, findsOneWidget,
            reason: "Deveria existir um widget com a key 'search-bar'");
        await tester.tap(searchBarFinder);
        await tester.enterText(searchBarFinder, '1');
        await tester.pumpAndSettle();

        //----------------Check new Hospitals-------------------
        final Finder listViewFinder2 = find.byKey(Key('list-view'));
        expect(listViewFinder2, findsOneWidget);
        final Finder listTilesFinder2 =
        find.descendant(of: listViewFinder2, matching: find.byType(ListTile));
        final tiles2 = List.from(tester.widgetList<ListTile>(listTilesFinder2));
        expect(tiles2.length, 1);

        await tester.pumpAndSettle();

        // go to list
        var listBottomBarItemFinder = find.byKey(Key('lista-bottom-bar-item'));
        expect(listBottomBarItemFinder, findsOneWidget);
        await tester.tap(listBottomBarItemFinder);
        await tester.pumpAndSettle();

      });

  testWidgets('Double Submission check average',
          (WidgetTester tester) async {

        await tester.pumpWidget(MultiProvider(
          providers: [
            Provider<HttpSnsDataSource>.value(value: FakeHttpSnsDataSource()),
            Provider<SqfliteSnsDataSource>.value(value: FakeSqfliteSnsDataSource()),
            Provider<LocationModule>.value(value: FakeLocationModule()),
            Provider<ConnectivityModule>.value(value: FakeConnectivityModule()),
          ],
          child: const MyApp(),
        ));

        // have to wait for async initializations
        await tester.pumpAndSettle(Duration(milliseconds: 200));

        var avaliacoesBottomBarItemFinder =
        find.byKey(Key('avaliacoes-bottom-bar-item'));
        expect(avaliacoesBottomBarItemFinder, findsOneWidget,
            reason:
            "Deveria existir um NavigationDestination com a key 'avaliacoes-bottom-bar-item'");
        await tester.tap(avaliacoesBottomBarItemFinder);
        await tester.pumpAndSettle();

        final Finder hospitalSelectionViewFinder =
        find.byKey(Key('evaluation-hospital-selection-field'));
        expect(hospitalSelectionViewFinder, findsOneWidget,
            reason:
            "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-hospital-selection-field'");
        expect(tester.widget(hospitalSelectionViewFinder),
            isA<TestableFormField<Hospital>>(),
            reason:
            "O widget com a key 'evaluation-hospital-selection-field' deveria ser um TestableFormField<Hospital>");
        TestableFormField<Hospital> hospitalSelectionFormField =
        tester.widget(hospitalSelectionViewFinder);

        final Finder ratingViewFinder = find.byKey(Key('evaluation-rating-field'));
        expect(ratingViewFinder, findsOneWidget,
            reason:
            "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-rating-field'");
        expect(tester.widget(ratingViewFinder), isA<TestableFormField<int>>(),
            reason:
            "O widget com a key 'evaluation-rating-field' deveria ser um TestableFormField<int>");
        TestableFormField<int> ratingFormField = tester.widget(ratingViewFinder);

        final Finder dateTimeViewFinder =
        find.byKey(Key('evaluation-datetime-field'));
        expect(dateTimeViewFinder, findsOneWidget,
            reason:
            "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-datetime-field'");
        expect(
            tester.widget(dateTimeViewFinder), isA<TestableFormField<DateTime>>(),
            reason:
            "O widget com a key 'evaluation-datetime-field' deveria ser um TestableFormField<DateTime>");
        TestableFormField<DateTime> dateTimeFormField =
        tester.widget(dateTimeViewFinder);

        final Finder commentViewFinder =
        find.byKey(Key('evaluation-comment-field'));
        expect(commentViewFinder, findsOneWidget,
            reason:
            "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-comment-field'");
        expect(tester.widget(commentViewFinder), isA<TestableFormField<String>>(),
            reason:
            "O widget com a key 'evaluation-comment-field' deveria ser um TestableFormField<String>");
        TestableFormField<String> commentFormField =
        tester.widget(commentViewFinder);

        // using "an hour ago" instead of current time since probably the form field will have its default value set to now
        var aHourAgo = DateTime.now().subtract(Duration(hours: 1));
        hospitalSelectionFormField.setValue(FakeHttpSnsDataSource().hospitals[0]);
        ratingFormField.setValue(4); // don't set the value for now
        dateTimeFormField.setValue(aHourAgo);
        commentFormField.setValue("No comments");

        final Finder submitButtonViewFinder =
        find.byKey(Key('evaluation-form-submit-button'));
        expect(submitButtonViewFinder, findsOneWidget,
            reason:
            "No ecrã do formulário, deveria existir um Widget com a key 'evaluation-form-submit-button'");
        await tester.tap(submitButtonViewFinder);
        await tester.pumpAndSettle();

        aHourAgo = DateTime.now().subtract(Duration(hours: 1));
        hospitalSelectionFormField.setValue(FakeHttpSnsDataSource().hospitals[0]);
        ratingFormField.setValue(3); // don't set the value for now
        dateTimeFormField.setValue(aHourAgo);
        commentFormField.setValue("No comments");

        await tester.tap(submitButtonViewFinder);
        await tester.pumpAndSettle();

        // go to list
        var listaBottomBar = find.byKey(Key('lista-bottom-bar-item'));
        expect(listaBottomBar, findsOneWidget);
        await tester.tap(listaBottomBar);
        await tester.pumpAndSettle(Duration(seconds: 2));

        final Finder listViewFinder = find.byKey(Key('list-view'));
        expect(listViewFinder, findsOneWidget);
        final Finder listTilesFinder = find.descendant(of: listViewFinder, matching: find.byType(ListTile));

        await tester.tap(listTilesFinder.first);
        await tester.pumpAndSettle(Duration(seconds: 5));

        expect(find.text('Média de avaliações: 3.5'), findsAtLeastNWidgets(1),
            reason: "Deveria existir media de 3.5' (primeiro elemento da lista)");
      });

  testWidgets('Check DashBoard',
          (WidgetTester tester) async {

        await tester.pumpWidget(MultiProvider(
          providers: [
            Provider<HttpSnsDataSource>.value(value: FakeHttpSnsDataSource()),
            Provider<SqfliteSnsDataSource>.value(value: FakeSqfliteSnsDataSource()),
            Provider<LocationModule>.value(value: FakeLocationModule()),
            Provider<ConnectivityModule>.value(value: FakeConnectivityModule()),
          ],
          child: const MyApp(),
        ));

        // have to wait for async initializations
        await tester.pumpAndSettle(Duration(milliseconds: 200));

        var avaliacoesBottomBarItemFinder =
        find.byKey(Key('dashboard-bottom-bar-item'));
        expect(avaliacoesBottomBarItemFinder, findsOneWidget,
            reason:
            "Deveria existir um NavigationDestination com a key 'avaliacoes-bottom-bar-item'");
        await tester.tap(avaliacoesBottomBarItemFinder);
        await tester.pumpAndSettle();

        expect(find.text('Sem avaliações'), findsAtLeastNWidgets(1),
            reason: "Deveria existir media de 3.5' (primeiro elemento da lista)");
      });
}
