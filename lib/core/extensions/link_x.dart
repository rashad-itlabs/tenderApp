import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import 'context_x.dart';

extension LinkX on BuildContext {
  /// Ünvanı brauzerdə (və ya uyğun tətbiqdə) açır.
  Future<void> openLink(String url) async {
    final uri = Uri.tryParse(url);
    final ok = uri != null && uri.hasScheme && await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) showSnack(l10n.commonError, tone: SnackTone.error);
  }
}
