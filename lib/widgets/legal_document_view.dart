import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truetruck/constants/app_colors.dart';
import 'package:truetruck/services/legal_api.dart';
import 'package:truetruck/services/translation_service.dart';

class LegalDocumentView extends StatefulWidget {
  const LegalDocumentView({
    super.key,
    required this.fallbackTitle,
    required this.loader,
  });

  final String fallbackTitle;
  final Future<LegalApiResponse> Function() loader;

  @override
  State<LegalDocumentView> createState() => _LegalDocumentViewState();
}

class _LegalDocumentViewState extends State<LegalDocumentView> {
  bool _isLoading = true;
  String? _errorMessage;
  LegalDocumentData? _document;

  String _tr(String text) => TranslationService.instance.tr(text);
  double _fs(double base) => TranslationService.instance.fontSize(base).sp;

  @override
  void initState() {
    super.initState();
    TranslationService.instance.addListener(_onTranslationChanged);
    _loadDocument();
  }

  @override
  void dispose() {
    TranslationService.instance.removeListener(_onTranslationChanged);
    super.dispose();
  }

  void _onTranslationChanged() {
    if (!mounted) return;
    if (_document != null &&
        TranslationService.instance.currentLanguage !=
            TranslationService.english) {
      _pretranslateDocument(_document!);
    }
    setState(() {});
  }

  Future<void> _pretranslateDocument(LegalDocumentData doc) async {
    final List<String> texts = [
      if (doc.pageTitle.isNotEmpty) doc.pageTitle else widget.fallbackTitle,
      if (doc.intro != null) ...[
        doc.intro!.title,
        doc.intro!.description,
      ],
      for (final LegalSection s in doc.sections) ...[
        s.title,
        s.description,
      ],
    ];
    await TranslationService.instance.translateBatch(texts);
  }

  Future<void> _loadDocument() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final LegalApiResponse response = await widget.loader();
    if (!mounted) return;

    if (response.status && response.data != null) {
      final LegalDocumentData doc = response.data!;
      if (TranslationService.instance.currentLanguage !=
          TranslationService.english) {
        await _pretranslateDocument(doc);
        if (!mounted) return;
      }
      setState(() {
        _document = doc;
        _isLoading = false;
      });
    } else {
      final String errMsg = response.message.isNotEmpty
          ? response.message
          : 'Unable to load ${widget.fallbackTitle}.';
      if (TranslationService.instance.currentLanguage !=
          TranslationService.english) {
        await TranslationService.instance.translateBatch([errMsg]);
        if (!mounted) return;
      }
      setState(() {
        _errorMessage = errMsg;
        _isLoading = false;
      });
    }
  }

  IconData _resolveIcon(String name) {
    switch (name.toLowerCase()) {
      case 'shield':
        return Icons.verified_user_outlined;
      case 'gavel':
        return Icons.gavel_rounded;
      case 'user_search':
        return Icons.person_search_outlined;
      case 'settings':
        return Icons.settings_suggest_outlined;
      case 'share':
        return Icons.share_outlined;
      case 'location':
        return Icons.location_on_outlined;
      case 'security':
        return Icons.lock_outline;
      case 'user_settings':
        return Icons.manage_accounts_outlined;
      case 'update':
        return Icons.update;
      case 'support':
        return Icons.support_agent_outlined;
      default:
        return Icons.article_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final String rawTitle = (_document?.pageTitle.isNotEmpty ?? false)
        ? _document!.pageTitle
        : widget.fallbackTitle;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(12.w, 10.h, 16.w, 10.h),
                child: Row(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(20.r),
                      onTap: () => Navigator.of(context).maybePop(),
                      child: Padding(
                        padding: EdgeInsets.all(6.w),
                        child: Icon(
                          Icons.arrow_back,
                          size: 22.sp,
                          color: AppColors.primaryColor,
                        ),
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: Text(
                        _tr(rawTitle),
                        style: GoogleFonts.poppins(
                          fontSize: _fs(20),
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryColor),
      );
    }

    if (_errorMessage != null || _document == null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 40.sp,
                color: AppColors.primaryColor,
              ),
              SizedBox(height: 12.h),
              Text(
                _tr(_errorMessage ?? 'Something went wrong.'),
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: _fs(13.5),
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: 16.h),
              ElevatedButton(
                onPressed: _loadDocument,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                ),
                child: Text(
                  _tr('Retry'),
                  style: GoogleFonts.poppins(
                    fontSize: _fs(14),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final LegalDocumentData doc = _document!;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (doc.intro != null) ...[
            _IntroCard(
              icon: _resolveIcon(doc.intro!.icon),
              intro: doc.intro!,
            ),
            SizedBox(height: 14.h),
          ],
          if (doc.sections.isNotEmpty)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: AppColors.legalCardBorder,
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < doc.sections.length; i++) ...[
                    _SectionItem(
                      section: doc.sections[i],
                      icon: doc.sections[i].icon.isNotEmpty
                          ? _resolveIcon(doc.sections[i].icon)
                          : null,
                    ),
                    if (i < doc.sections.length - 1)
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.legalCardBorder,
                      ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _IntroCard extends StatelessWidget {
  const _IntroCard({
    required this.icon,
    required this.intro,
  });

  final IconData icon;
  final LegalIntro intro;

  @override
  Widget build(BuildContext context) {
    final TranslationService ts = TranslationService.instance;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: AppColors.legalIntroBg,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: AppColors.legalCardBorder,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 20.sp,
                color: AppColors.primaryColor,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  ts.tr(intro.title),
                  style: GoogleFonts.poppins(
                    fontSize: ts.fontSize(15).sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryColor,
                  ),
                ),
              ),
            ],
          ),
          if (intro.description.isNotEmpty) ...[
            SizedBox(height: 8.h),
            Text(
              ts.tr(intro.description),
              style: GoogleFonts.poppins(
                fontSize: ts.fontSize(13).sp,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionItem extends StatelessWidget {
  const _SectionItem({
    required this.section,
    this.icon,
  });

  final LegalSection section;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final TranslationService ts = TranslationService.instance;
    if (icon != null) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 1.h),
              child: Icon(
                icon,
                size: 21.sp,
                color: AppColors.primaryColor,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ts.tr(section.title),
                    style: GoogleFonts.poppins(
                      fontSize: ts.fontSize(15).sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  if (section.description.isNotEmpty) ...[
                    SizedBox(height: 6.h),
                    Text(
                      ts.tr(section.description),
                      style: GoogleFonts.poppins(
                        fontSize: ts.fontSize(13).sp,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }

    final String translatedTitle = ts.tr(section.title);
    final String heading = section.id > 0
        ? '${section.id}. $translatedTitle'
        : translatedTitle;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: GoogleFonts.poppins(
              fontSize: ts.fontSize(15).sp,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryColor,
            ),
          ),
          if (section.description.isNotEmpty) ...[
            SizedBox(height: 6.h),
            Text(
              ts.tr(section.description),
              style: GoogleFonts.poppins(
                fontSize: ts.fontSize(13).sp,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
