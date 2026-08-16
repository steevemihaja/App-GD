import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ecodechets/main.dart';

void main() {
  testWidgets('L\'application se lance et affiche l\'écran de connexion', (WidgetTester tester) async {
    await tester.pumpWidget(const EcoDechetsApp());
    await tester.pump();

    expect(find.text('EcoDéchets'), findsOneWidget);
  });
}
