import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/analytics/app_events.dart';
import '../../../../core/analytics/on_shown.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../domain/entities/contacts_directory.dart';
import 'contact_row_card.dart';

/// Paketsiz hesabda siyahının yeri: bulanıq, uydurma sətirlər. Burada əsl ad ola bilməz.
class ContactsTeaser extends StatelessWidget {
  const ContactsTeaser({super.key});

  static const _invented = [
    OrganisationRow(key: '1', name: 'Bir təşkilatın adı', people: 2, tenders: 10, openTenders: 1),
    OrganisationRow(key: '2', name: 'Digər təşkilatın uzun adı burada', people: 1, tenders: 20),
    OrganisationRow(key: '3', name: 'Üçüncü təşkilat', people: 3, tenders: 10, openTenders: 2),
    OrganisationRow(key: '4', name: 'Başqa bir idarənin adı', people: 1, tenders: 30),
  ];

  @override
  Widget build(BuildContext context) => OnShown(
        onShown: () => appEvents?.stop(StopWhat.contacts),
        child: _blurred(),
      );

  Widget _blurred() => ExcludeSemantics(
        child: IgnorePointer(
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              child: Column(
                children: [
                  for (final row in _invented) ...[
                    ContactRowCard(row: row, opened: false, onOpen: () {}),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
}
