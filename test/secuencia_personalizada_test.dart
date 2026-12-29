import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:showcaseview/showcaseview.dart';

void main() {
  testWidgets(
      'conserva los punteros y el avance configurable al tocar el texto',
      (tester) async {
    const scope = 'tutorial';
    final inicio = GlobalKey();
    final gesto = GlobalKey();
    final fin = GlobalKey();
    var toques = 0;
    final completados = <GlobalKey>[];
    final finales = <String>[];
    final avisos = <String>[];
    final vista = ShowcaseView.register(
      scope: scope,
      onFinish: finales.add,
      onComplete: (_, key) => completados.add(key),
      disableMovingAnimation: true,
      disableScaleAnimation: true,
    )..addOnFinishCallback(avisos.add);
    addTearDown(vista.unregister);
    const control = SizedBox.square(dimension: 60);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Showcase(
                  key: inicio,
                  scope: scope,
                  description: 'Primero',
                  advanceOnTooltipTap: false,
                  onToolTipClick: () => toques++,
                  child: control,
                ),
                Showcase(
                  key: gesto,
                  scope: scope,
                  stepType: ShowcaseStepType.pointer,
                  pointerConfig: ShowcasePointerConfig(
                    gesture: ShowcasePointerGestureType.swipeHorizontal,
                    message: const Text('Deslizar'),
                  ),
                  child: control,
                ),
                Showcase(
                  key: fin,
                  scope: scope,
                  stepType: ShowcaseStepType.combined,
                  pointerConfig:
                      ShowcasePointerConfig(message: const Text('Tocar')),
                  description: 'Fin',
                  child: control,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    vista.startShowCase([inicio, gesto, fin]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Primero'));
    await tester.pump();
    expect(toques, 1);
    expect(vista.getActiveShowcaseKey, inicio);
    await tester.tapAt(tester.getCenter(find.byKey(inicio)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(vista.getActiveShowcaseKey, gesto);
    expect(find.text('Deslizar'), findsOneWidget);
    final dedo = find.byIcon(Icons.swipe).first;
    final x = tester.getCenter(dedo).dx;
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.getCenter(dedo).dx, isNot(x));
    await tester.tapAt(const Offset(10, 10));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Tocar'), findsOneWidget);
    expect(find.text('Fin'), findsOneWidget);
    await tester.tap(find.text('Fin'));
    await tester.pumpAndSettle();
    expect(completados, [inicio, gesto, fin]);
    expect(finales, [scope]);
    expect(avisos, [scope]);
    expect(vista.isShowCaseCompleted, isTrue);
  });
}
