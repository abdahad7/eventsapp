import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:eventsapp/screens/admin/admin_dashboard.dart';
import 'package:eventsapp/screens/pending_approval_screen.dart';
import 'package:eventsapp/screens/subadmin/sub_admin_dashboard.dart';
import 'package:eventsapp/screens/user/user_dashboard.dart';
import 'package:flutter/material.dart';

import 'auth_service.dart';

class NavigationService {
  final AuthService _authService = AuthService();

  void navigateToDashboard(BuildContext context, DocumentSnapshot userDoc) {
    if (!userDoc.exists) {
      // Handle case where user document doesn't exist
      return;
    }

    String role = userDoc.get('role');
    bool approved = userDoc.get('approved');

    if (role == 'admin') {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const AdminDashboard()), (
          route) => false
      );
    } else if (role == 'sub_admin') {
      if (approved) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const SubAdminDashboard()), (
            route) => false
        );
      } else {
        _authService.logout();
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
              builder: (context) => const PendingApprovalScreen()), (
            route) => false
        );
      }
    } else { // 'user'
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const UserDashboard()), (
          route) => false
      );
    }
  }
}
