import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:messmanager/core/motion/motion_kit.dart';

void main() {
  testWidgets('Entrance, StateSwitcher, CountUpText, RollingText, Shake, and MorphButton render and respect reduced motion', (
    tester,
  ) async {
    var tapped = 0;
    var tabIndex = 0;

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              return Scaffold(
                extendBody: true,
                body: ListView(
                  children: [
                    const Entrance(index: 0, child: Text('Header')),
                    StateSwitcher(
                      stateKey: tabIndex,
                      child: Text('Tab $tabIndex'),
                    ),
                    CountUpText(
                      value: 125000,
                      from: 0,
                      format: (v) => 'BDT ${v.round()}',
                    ),
                    RollingText('$tabIndex'),
                    Shake(trigger: tabIndex, child: const Text('Form')),
                    MorphButton(
                      label: 'Submit',
                      status: tabIndex == 0 ? ActionStatus.idle : ActionStatus.success,
                      onPressed: () => tapped++,
                    ),
                  ],
                ),
                bottomNavigationBar: GlassNavBar(
                  currentIndex: tabIndex,
                  onTap: (i) => setState(() => tabIndex = i),
                  items: const [
                    GlassNavItem(icon: Icons.home_outlined, label: 'Home'),
                    GlassNavItem(icon: Icons.wallet_outlined, label: 'Wallet'),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Header'), findsOneWidget);
    expect(find.text('Tab 0'), findsOneWidget);
    expect(find.text('BDT 125000'), findsOneWidget);

    await tester.tap(find.text('Submit'));
    await tester.pump();
    expect(tapped, 1);

    await tester.tap(find.text('Wallet'));
    await tester.pumpAndSettle();
    expect(find.text('Tab 1'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
  });
}
