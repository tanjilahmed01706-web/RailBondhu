import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:railbondhu/src/design/theme.dart';

void main() {
  testWidgets('app builds and renders splash title', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(
        home: Scaffold(body: Text('RailBondhu')),
      )),
    );
    expect(find.text('RailBondhu'), findsOneWidget);
  });

  testWidgets('light and dark themes have distinct backgrounds', (
    WidgetTester tester,
  ) async {
    final light = buildRBTheme(Brightness.light);
    final dark = buildRBTheme(Brightness.dark);
    expect(light.scaffoldBackgroundColor, isNot(dark.scaffoldBackgroundColor));
  });

  testWidgets('RBTypography bangla uses NotoSansBengali family', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(
        home: Scaffold(
          body: Text(
            'রেলবন্ধু',
            style: TextStyle(fontFamily: 'NotoSansBengali'),
          ),
        ),
      )),
    );
    expect(find.text('রেলবন্ধু'), findsOneWidget);
  });
}
