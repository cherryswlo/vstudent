import 'package:flutter/services.dart';
import 'package:vit_ap_student_app/core/utils/otp_input.dart';

/// Whatever was copied is taken as the code, without checking its shape (see
/// `otp_input.dart`). A code already submitted once is not sent again, so a
/// rejected one isn't retried every time the app comes back.
String? otpToAutoSubmit({
  required String fieldText,
  required String? clipboardText,
  required String? lastAutoSubmitted,
}) {
  if (normalizeOtp(fieldText).isNotEmpty) return null;
  final String code = normalizeOtp(clipboardText ?? '');
  if (code.isEmpty || code == lastAutoSubmitted) return null;
  return code;
}

Future<String?> copiedOtpToAutoSubmit({
  required String fieldText,
  required String? lastAutoSubmitted,
}) async {
  if (normalizeOtp(fieldText).isNotEmpty) return null;
  // Unlike reading the text, this doesn't raise the iOS paste prompt.
  if (!await Clipboard.hasStrings()) return null;
  final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
  return otpToAutoSubmit(
    fieldText: fieldText,
    clipboardText: data?.text,
    lastAutoSubmitted: lastAutoSubmitted,
  );
}
