import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:truetruck/constants/app_colors.dart';
import 'package:truetruck/services/translation_service.dart';
import 'package:truetruck/services/truck_api.dart';
import 'package:truetruck/truck_owner/add_truck/add_truck_models.dart';
import 'package:truetruck/truck_owner/add_truck/add_truck_widgets.dart';
import 'package:truetruck/truck_owner/add_truck/additional_info_screen.dart';
import 'package:truetruck/widgets/platform_image.dart';

class VehiclePhotosScreen extends StatefulWidget {
  const VehiclePhotosScreen({super.key, required this.listingData});

  final TruckListingData listingData;

  @override
  State<VehiclePhotosScreen> createState() => _VehiclePhotosScreenState();
}

class _VehiclePhotosScreenState extends State<VehiclePhotosScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  bool _isSubmitting = false;

  Future<void> _pickFromCamera() async {
    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      if (photo != null && mounted) {
        setState(() => widget.listingData.photoPaths.add(photo.path));
      }
    } catch (_) {
      _showMessage('Unable to open camera on this device.');
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final List<XFile> photos = await _imagePicker.pickMultiImage(
        imageQuality: 85,
      );
      if (photos.isNotEmpty && mounted) {
        setState(() {
          widget.listingData.photoPaths.addAll(photos.map((e) => e.path));
        });
      }
    } catch (_) {
      _showMessage('Unable to open gallery on this device.');
    }
  }

  Future<void> _pickDocument({required bool isRc}) async {
    try {
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
        withData: kIsWeb,
      );
      if (result != null && result.files.isNotEmpty && mounted) {
        final PlatformFile file = result.files.first;
        final String? filePath = kIsWeb ? null : file.path;
        if (filePath == null && file.bytes == null) return;
        setState(() {
          if (isRc) {
            widget.listingData.rcDocPath = filePath;
            widget.listingData.rcDocBytes = file.bytes;
            widget.listingData.rcDocName = file.name;
          } else {
            widget.listingData.permitDocPath = filePath;
            widget.listingData.permitDocBytes = file.bytes;
            widget.listingData.permitDocName = file.name;
          }
        });
      }
    } catch (_) {
      _showMessage('Unable to open file picker.');
    }
  }

  Future<void> _previewDocument({
    String? path,
    Uint8List? bytes,
    String? name,
  }) async {
    if (path == null && bytes == null) return;
    final String checkName = (name ?? path ?? '').toLowerCase();
    final bool isImage = checkName.endsWith('.jpg') ||
        checkName.endsWith('.jpeg') ||
        checkName.endsWith('.png');

    if (!kIsWeb && path != null) {
      try {
        final result = await OpenFilex.open(path);
        if (result.type == ResultType.done) return;
      } catch (_) {
        // Fallback to in-app preview dialog below if external viewer is unavailable.
      }
    }

    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          name ?? 'Uploaded Document',
          style: GoogleFonts.poppins(
            fontSize: 15.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: isImage
            ? ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: PlatformImage(
                  path: path,
                  bytes: bytes,
                  fit: BoxFit.contain,
                ),
              )
            : Text(
                name ?? path ?? 'Uploaded file',
                style: GoogleFonts.poppins(fontSize: 12.sp),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _handleNext() async {
    if (_isSubmitting) return;
    final int? truckId = widget.listingData.truckId;
    if (truckId == null || truckId <= 0) {
      _showMessage('Truck ID missing. Please save Step 1 details first.');
      return;
    }

    setState(() => _isSubmitting = true);
    final TruckStepApiResponse result = await TruckApi.submitStep2(
      truckId: truckId,
      photoPaths: widget.listingData.photoPaths,
      rcDocPath: widget.listingData.rcDocPath,
      rcDocBytes: widget.listingData.rcDocBytes,
      rcDocName: widget.listingData.rcDocName,
      permitDocPath: widget.listingData.permitDocPath,
      permitDocBytes: widget.listingData.permitDocBytes,
      permitDocName: widget.listingData.permitDocName,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (!result.success) {
      _showMessage(
        result.message.isNotEmpty
            ? result.message
            : 'Unable to save photos and documents.',
      );
      return;
    }

    if (result.truck != null) {
      widget.listingData.applyServerTruck(result.truck!);
    }

    Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            AdditionalInfoScreen(listingData: widget.listingData),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<String> photos = widget.listingData.photoPaths;

    return ListenableBuilder(
      listenable: TranslationService.instance,
      builder: (context, _) {
        final TranslationService ts = TranslationService.instance;
        return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            const AddTruckAppBar(title: 'Truck Listing'),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(18.w, 4.h, 18.w, 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AddTruckStepIndicator(currentStep: 2),
                    SizedBox(height: 6.h),
                    _SectionTitleWithAsterisk(title: 'Vehicle Photos'),
                    SizedBox(height: 12.h),
                    DottedBorder(
                      color: const Color(0x8C0B2C7A),
                      strokeWidth: 2,
                      dashPattern: const [6, 5],
                      borderType: BorderType.RRect,
                      radius: Radius.circular(14.r),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 22.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEDF2F9),
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Column(
                          children: [
                            Image.asset(
                              'assets/add_truck/camera_plus.png',
                              width: 52.w,
                              height: 52.w,
                              fit: BoxFit.contain,
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              ts.tr('Add vehicle photos'),
                              style: GoogleFonts.poppins(
                                fontSize: ts.fontSize(16).sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryColor,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              ts.tr(
                                'Show the front, side and rear of your truck',
                              ),
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: ts.fontSize(12).sp,
                                fontWeight: FontWeight.w400,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            SizedBox(height: 18.h),
                            Row(
                              children: [
                                Expanded(
                                  child: _PhotoActionButton(
                                    icon: Icons.photo_camera_outlined,
                                    label: 'Take Photo',
                                    onTap: _pickFromCamera,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: _PhotoActionButton(
                                    icon: Icons.photo_library_outlined,
                                    label: 'Gallery',
                                    onTap: _pickFromGallery,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (photos.isNotEmpty) ...[
                      SizedBox(height: 14.h),
                      SizedBox(
                        height: 80.h,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: photos.length,
                          separatorBuilder: (_, _) => SizedBox(width: 10.w),
                          itemBuilder: (context, index) {
                            return Stack(
                              clipBehavior: Clip.none,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10.r),
                                  child: PlatformImage(
                                    path: photos[index],
                                    width: 80.w,
                                    height: 80.h,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  top: 4.h,
                                  right: 4.w,
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() => photos.removeAt(index));
                                    },
                                    child: Container(
                                      width: 20.w,
                                      height: 20.w,
                                      decoration: const BoxDecoration(
                                        color: Colors.black54,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.close,
                                        size: 13.sp,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                    SizedBox(height: 22.h),
                    _SectionTitleWithAsterisk(title: 'Documents'),
                    SizedBox(height: 4.h),
                    Text(
                      ts.tr(
                        'Upload vehicle documents to get a verified badge.',
                      ),
                      style: GoogleFonts.poppins(
                        fontSize: ts.fontSize(12.5).sp,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    _DocumentUploadCard(
                      title: 'Vehicle RC (Registration Certificate)',
                      isUploaded: widget.listingData.rcDocPath != null ||
                          widget.listingData.rcDocBytes != null ||
                          (widget.listingData.remoteRcDocUrl?.isNotEmpty ??
                              false),
                      fileName: widget.listingData.rcDocName ??
                          widget.listingData.remoteRcDocUrl
                              ?.split('/')
                              .last,
                      onUploadTap: () => _pickDocument(isRc: true),
                      onPreviewTap: () => _previewDocument(
                        path: widget.listingData.rcDocPath,
                        bytes: widget.listingData.rcDocBytes,
                        name: widget.listingData.rcDocName ??
                            widget.listingData.remoteRcDocUrl,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    _DocumentUploadCard(
                      title: 'Permit (All India / Tamil Nadu)',
                      isUploaded: widget.listingData.permitDocPath != null ||
                          widget.listingData.permitDocBytes != null ||
                          (widget.listingData.remotePermitDocUrl?.isNotEmpty ??
                              false),
                      fileName: widget.listingData.permitDocName ??
                          widget.listingData.remotePermitDocUrl
                              ?.split('/')
                              .last,
                      onUploadTap: () => _pickDocument(isRc: false),
                      onPreviewTap: () => _previewDocument(
                        path: widget.listingData.permitDocPath,
                        bytes: widget.listingData.permitDocBytes,
                        name: widget.listingData.permitDocName ??
                            widget.listingData.remotePermitDocUrl,
                      ),
                    ),
                    SizedBox(height: 28.h),
                    AddTruckGradientButton(
                      label: 'Next',
                      isLoading: _isSubmitting,
                      onPressed: _handleNext,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
        );
      },
    );
  }
}

class _SectionTitleWithAsterisk extends StatelessWidget {
  const _SectionTitleWithAsterisk({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: TranslationService.instance.tr(title),
        style: GoogleFonts.poppins(
          fontSize: TranslationService.instance.fontSize(16).sp,
          fontWeight: FontWeight.w600,
          color: AppColors.primaryColor,
        ),
        children: [
          TextSpan(
            text: ' *',
            style: GoogleFonts.poppins(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFE53935),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoActionButton extends StatelessWidget {
  const _PhotoActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(10.r),
        onTap: onTap,
        child: Container(
          height: 40.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: const Color(0xFF8AA2C8),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18.sp, color: AppColors.primaryColor),
              SizedBox(width: 8.w),
              Text(
                TranslationService.instance.tr(label),
                style: GoogleFonts.poppins(
                  fontSize: TranslationService.instance.fontSize(13).sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DocumentUploadCard extends StatelessWidget {
  const _DocumentUploadCard({
    required this.title,
    required this.isUploaded,
    required this.fileName,
    required this.onUploadTap,
    required this.onPreviewTap,
  });

  final String title;
  final bool isUploaded;
  final String? fileName;
  final VoidCallback onUploadTap;
  final VoidCallback onPreviewTap;

  bool get _isUploaded => isUploaded;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: const Color(0x80C5C6D3),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            offset: Offset(0, 1),
            blurRadius: 2,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFEDF2F9),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.description_outlined,
                  size: 20.sp,
                  color: AppColors.primaryColor,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      TranslationService.instance.tr(title),
                      style: GoogleFonts.poppins(
                        fontSize: TranslationService.instance.fontSize(13).sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    if (_isUploaded)
                      Row(
                        children: [
                          Icon(
                            Icons.verified,
                            size: 14.sp,
                            color: const Color(0xFF156E32),
                          ),
                          SizedBox(width: 4.w),
                          Expanded(
                            child: Text(
                              fileName?.isNotEmpty == true
                                  ? 'Uploaded • $fileName'
                                  : 'Uploaded',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF156E32),
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      Text(
                        TranslationService.instance.tr('Upload PDF or photo'),
                        style: GoogleFonts.poppins(
                          fontSize:
                              TranslationService.instance.fontSize(12).sp,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              if (_isUploaded)
                InkWell(
                  borderRadius: BorderRadius.circular(18.r),
                  onTap: onPreviewTap,
                  child: Padding(
                    padding: EdgeInsets.all(6.w),
                    child: Icon(
                      Icons.remove_red_eye_outlined,
                      size: 22.sp,
                      color: AppColors.primaryColor,
                    ),
                  ),
                )
              else
                Material(
                  color: AppColors.ctaBlue,
                  borderRadius: BorderRadius.circular(8.r),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8.r),
                    onTap: onUploadTap,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 7.h,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.upload_outlined,
                            size: 15.sp,
                            color: Colors.white,
                          ),
                          SizedBox(width: 5.w),
                          Text(
                            TranslationService.instance.tr('Upload'),
                            style: GoogleFonts.poppins(
                              fontSize:
                                  TranslationService.instance.fontSize(12).sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (_isUploaded) ...[
            SizedBox(height: 10.h),
            const Divider(height: 1, color: Color(0xFFE6E8F0)),
            SizedBox(height: 10.h),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: onUploadTap,
                icon: Icon(
                  Icons.sync,
                  size: 15.sp,
                  color: AppColors.primaryColor,
                ),
                label: Text(
                  TranslationService.instance.tr('Replace'),
                  style: GoogleFonts.poppins(
                    fontSize: TranslationService.instance.fontSize(12).sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primaryColor,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  side: const BorderSide(color: Color(0xFFC5C6D3)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
