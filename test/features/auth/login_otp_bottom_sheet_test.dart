import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vit_ap_student_app/features/auth/view/widgets/login_otp_bottom_sheet.dart';
import 'package:vit_ap_student_app/features/auth/viewmodel/login_otp_viewmodel.dart';

import '../../helpers/fake_clipboard.dart';

class _FakeLoginOtpViewModel extends LoginOtpViewModel {
  _FakeLoginOtpViewModel(this.submitted, {required this.reject});

  final List<String> submitted;
  final bool reject;

  @override
  AsyncValue<void>? build() => null;

  @override
  Future<void> submitOtp(String otpCode) async {
    submitted.add(otpCode);
    state = reject
        ? const AsyncValue.error('Invalid OTP', StackTrace.empty)
        : const AsyncValue.data(null);
  }
}

void main() {
  late FakeClipboard clipboard;
  late List<String> submitted;

  setUp(() {
    clipboard = FakeClipboard();
    submitted = [];
  });

  Future<void> openSheet(WidgetTester tester, {bool reject = false}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          loginOtpViewModelProvider.overrideWith(
            () => _FakeLoginOtpViewModel(submitted, reject: reject),
          ),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showLoginOtpBottomSheet(context: context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  String fieldText(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).controller!.text;

  testWidgets('verifies a code copied while away', (tester) async {
    await openSheet(tester);
    clipboard.text = 'DCNp7H=t\n';

    await returnToApp(tester);
    await tester.pumpAndSettle();

    expect(submitted, ['DCNp7H=t']);
    expect(find.text('OTP Verification'), findsNothing);
  });

  testWidgets('leaves a partly typed code alone', (tester) async {
    await openSheet(tester);
    await tester.enterText(find.byType(TextField), 'DCN');
    clipboard.text = 'K4#h@Erhk';

    await returnToApp(tester);

    expect(submitted, isEmpty);
    expect(fieldText(tester), 'DCN');
    expect(clipboard.reads, 0);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('does not resubmit a rejected code on the next return', (
    tester,
  ) async {
    // Locks down a wrong code being sent again every time the student goes
    // back to Gmail and returns.
    await openSheet(tester, reject: true);
    clipboard.text = 'DCNp7H=t';

    await returnToApp(tester);
    expect(fieldText(tester), 'DCNp7H=t');
    expect(find.text('Invalid OTP'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await returnToApp(tester);

    expect(submitted, ['DCNp7H=t']);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('shows an Open Gmail button', (tester) async {
    await openSheet(tester);
    expect(find.widgetWithText(OutlinedButton, 'Open Gmail'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
