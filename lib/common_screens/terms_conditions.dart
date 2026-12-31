import 'package:flutter/material.dart';
import 'package:truetruck/services/legal_api.dart';
import 'package:truetruck/widgets/legal_document_view.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalDocumentView(
      fallbackTitle: 'Terms & Conditions',
      loader: LegalApi.fetchTermsConditions,
    );
  }
}
