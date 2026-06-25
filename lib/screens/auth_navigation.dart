import 'package:flutter/material.dart';

import '../services/auth_service.dart';

Future<void> signOutToLogin(BuildContext context) async {
  await AuthService().signOut();

  if (!context.mounted) return;

  Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
}
