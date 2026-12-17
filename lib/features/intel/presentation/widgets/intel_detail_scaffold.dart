import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../subscription/presentation/widgets/locked_view.dart';
import '../bloc/detail/intel_detail_bloc.dart';

/// Profil və analitika ekranlarının ortaq quruluşu: başlıqda dövr seçimi, altında bölmələr.
class IntelDetailScaffold<T, Q> extends StatelessWidget {
  const IntelDetailScaffold({
    super.key,
    required this.title,
    required this.header,
    required this.sections,
    this.isTab = false,
  });

  final String title;
  final Widget Function(BuildContext context, IntelDetailState<T, Q> state) header;
  final List<Widget> Function(BuildContext context, T data) sections;

  /// Alt menyunun bölməsidir: geri düyməsi yoxdur, siyahının altında menyuya yer qalır.
  final bool isTab;

  Future<void> _refresh(BuildContext context) {
    final completer = Completer<void>();
    context.read<IntelDetailBloc<T, Q>>().add(IntelDetailRefreshed<Q>(completer: completer));
    return completer.future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<IntelDetailBloc<T, Q>, IntelDetailState<T, Q>>(
        // Əvvəlki nəticə ekrandadırsa, xəta onun yerini tutmur.
        listenWhen: (prev, curr) => curr.data != null && prev.status != curr.status && curr.status == LoadStatus.failure,
        listener: (context, state) => context.showSnack(state.failure!.localize(context.l10n), tone: SnackTone.error),
        builder: (context, state) => Column(
          children: [
            GradientHeader(
              child: Column(
                children: [HeaderAppBar(title: title, showBack: !isTab), const SizedBox(height: 8), header(context, state)],
              ),
            ),
            AnimatedOpacity(
              opacity: state.status == LoadStatus.loading && state.data != null ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: const LinearProgressIndicator(minHeight: 2, backgroundColor: Colors.transparent),
            ),
            Expanded(child: _body(context, state)),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, IntelDetailState<T, Q> state) {
    final data = state.data;
    if (data == null) {
      if (state.status != LoadStatus.failure) return const LoadingView();
      return state.failure!.code == FailureCode.notFound
          ? EmptyView(icon: Icons.search_off_rounded, title: context.l10n.intelEmpty)
          : FailureView(failure: state.failure!, onRetry: () => _refresh(context).ignore());
    }
    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: ListView(
        padding: EdgeInsets.fromLTRB(AppSpacing.page, 14, AppSpacing.page, isTab ? 120 : 40),
        physics: const AlwaysScrollableScrollPhysics(),
        children: sections(context, data),
      ),
    );
  }
}
