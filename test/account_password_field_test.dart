import 'package:chemvision/ui/widgets/account_password_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late TextEditingController controller;
  late GlobalKey<FormState> formKey;
  late int submissions;

  setUp(() {
    controller = TextEditingController();
    formKey = GlobalKey<FormState>();
    submissions = 0;
  });

  tearDown(() => controller.dispose());

  Future<void> mount(
    WidgetTester tester, {
    bool signingUp = false,
    bool enabled = true,
  }) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Form(
          key: formKey,
          child: AccountPasswordField(
            controller: controller,
            isSigningUp: signingUp,
            enabled: enabled,
            onSubmitted: () => submissions++,
          ),
        ),
      ),
    ),
  );

  bool obscured(WidgetTester tester) =>
      tester.widget<EditableText>(find.byType(EditableText)).obscureText;

  testWidgets('password visibility toggles without changing input', (tester) async {
    await mount(tester);
    await tester.enterText(find.byType(TextFormField), 'example123');
    expect(obscured(tester), isTrue);
    await tester.tap(find.byTooltip('显示密码'));
    await tester.pump();
    expect(obscured(tester), isFalse);
    expect(controller.text, 'example123');
    await tester.tap(find.byTooltip('隐藏密码'));
    await tester.pump();
    expect(obscured(tester), isTrue);
    expect(controller.text, 'example123');
  });

  testWidgets('mode and pending request restore masking', (tester) async {
    await mount(tester);
    await tester.tap(find.byTooltip('显示密码'));
    await tester.pump();
    await mount(tester, signingUp: true);
    expect(obscured(tester), isTrue);
    await tester.tap(find.byTooltip('显示密码'));
    await tester.pump();
    await mount(tester, signingUp: true, enabled: false);
    expect(obscured(tester), isTrue);
    expect(tester.widget<IconButton>(find.byType(IconButton)).onPressed, isNull);
    await mount(tester, signingUp: true);
    expect(obscured(tester), isTrue);
  });

  testWidgets('registration minimum is not imposed on existing accounts', (tester) async {
    await mount(tester);
    expect(formKey.currentState!.validate(), isFalse);
    await tester.enterText(find.byType(TextFormField), 'abc123');
    expect(formKey.currentState!.validate(), isTrue);
    await mount(tester, signingUp: true);
    expect(formKey.currentState!.validate(), isFalse);
    await tester.enterText(find.byType(TextFormField), 'example123');
    expect(formKey.currentState!.validate(), isTrue);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(submissions, 1);
  });
}
