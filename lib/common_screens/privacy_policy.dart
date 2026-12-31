import 'package:flutter/material.dart';
import 'package:truetruck/services/legal_api.dart';
import 'package:truetruck/widgets/legal_document_view.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalDocumentView(
      fallbackTitle: 'Privacy Policy',
      loader: LegalApi.fetchPrivacyPolicy,
    );
  }
}
