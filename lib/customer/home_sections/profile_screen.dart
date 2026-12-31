import 'package:flutter/material.dart';
import 'package:truetruck/customer/customer_profile_screen.dart';
import 'package:truetruck/services/app_session.dart';
import 'package:truetruck/truck_owner/home_sections/profile_screen.dart';

class CustomerAccountProfileScreen extends StatefulWidget {
  const CustomerAccountProfileScreen({
    super.key,
    this.onBack,
  });

  final VoidCallback? onBack;

  @override
  State<CustomerAccountProfileScreen> createState() =>
      _CustomerAccountProfileScreenState();
}

class _CustomerAccountProfileScreenState
    extends State<CustomerAccountProfileScreen> {
  Future<void> _openEditProfile() async {
    final String phone = AppSession.instance.readDetail('mobile').isNotEmpty
        ? AppSession.instance.readDetail('mobile')
        : AppSession.instance.mobile;

    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            CustomerProfileScreen(
          initialPhoneNumber: phone,
          isEditMode: true,
        ),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return OwnerProfileScreen(
      onBack: widget.onBack,
      onUpdateProfile: _openEditProfile,
    );
  }
}
