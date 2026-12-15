import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../core/config/api_config.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../domain/entities/payment.dart';
import '../bloc/payment/payment_bloc.dart';
import '../checkout_form.dart';

/// Bankın (Portmanat) ödəniş səhifəsi. Kart məlumatı yalnız burada yazılır və tətbiqə düşmür.
/// [CheckoutResult] ilə bağlanır; geri düyməsi `null` qaytarır.
class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key, required this.order});

  final PaymentOrder order;

  /// Server istifadəçini `/my-account?payment=...` ünvanına qaytarır.
  static CheckoutResult? resultOf(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.host != Uri.parse(ApiConfig.baseUrl).host || uri.path != '/my-account') return null;
    return switch (uri.queryParameters['payment']) {
      'success' => CheckoutResult.success,
      'pending' => CheckoutResult.pending,
      'failed' => CheckoutResult.failed,
      _ => null,
    };
  }

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  late final WebViewController _controller;
  var _loading = true;
  var _done = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: _onNavigation,
          // Android POST-dan sonrakı yönləndirməni onNavigationRequest-ə verməyə bilər.
          onPageStarted: (url) {
            if (!_finish(url) && mounted) setState(() => _loading = true);
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
        ),
      )
      ..loadHtmlString(CheckoutForm.html(widget.order), baseUrl: ApiConfig.baseUrl);
  }

  NavigationDecision _onNavigation(NavigationRequest request) {
    if (_finish(request.url)) return NavigationDecision.prevent;
    final uri = Uri.tryParse(request.url);
    const web = {'https', 'http', 'about', 'data', 'blob'};
    if (uri == null || web.contains(uri.scheme)) return NavigationDecision.navigate;
    // 3D Secure bankın öz tətbiqini aça bilər.
    launchUrl(uri, mode: LaunchMode.externalApplication).ignore();
    return NavigationDecision.prevent;
  }

  bool _finish(String url) {
    final result = CheckoutPage.resultOf(url);
    if (result == null) return false;
    if (!_done && mounted) {
      _done = true;
      Navigator.of(context).pop(result);
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          GradientHeader(
            padding: const EdgeInsets.only(bottom: 14),
            child: HeaderAppBar(title: context.l10n.paymentTitle),
          ),
          SizedBox(
            height: 3,
            child: _loading ? const LinearProgressIndicator(minHeight: 3) : null,
          ),
          Expanded(
            child: SafeArea(top: false, child: WebViewWidget(controller: _controller)),
          ),
        ],
      ),
    );
  }
}
