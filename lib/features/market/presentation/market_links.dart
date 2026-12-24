import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../app/di/injection.dart';
import '../../../app/router/app_routes.dart';
import '../../../core/extensions/link_x.dart';
import '../domain/entities/contract.dart';

/// Planlardan və müqavilələrdən keçidlər. `null` — açılası yer yoxdur.
extension MarketLinks on BuildContext {
  /// Tender bizdə varsa, tətbiqdə, yoxdursa, etender.gov.az-da açılır.
  VoidCallback? tenderLink({String? id, String? externalUrl}) => switch ((id, externalUrl)) {
        (final id?, _) => () => push(AppRoutes.tender(id)),
        (_, final url?) => () {
            appEvents?.portalClick(url);
            openLink(url);
          },
        _ => null,
      };

  /// Təşkilatın profili; profili yoxdursa, [otherwise].
  VoidCallback? buyerLink(String? key, {required bool hasProfile, required VoidCallback? otherwise}) =>
      key == null ? null : (hasProfile ? () => push(AppRoutes.buyer(key)) : otherwise);

  /// Şirkətin profili, profili yoxdursa, müqavilələri.
  VoidCallback? supplierLink(String? key, String? name, {required bool hasProfile}) => key == null
      ? null
      : hasProfile
          ? () => push(AppRoutes.competitor(key))
          : () => push(AppRoutes.contracts, extra: ContractFilter(supplierKey: key, companyName: name));
}
