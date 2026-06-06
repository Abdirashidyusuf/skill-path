import 'package:flutter/material.dart';

import 'login_view.dart';

/// Register view - redirects to unified AuthView with signup mode
class RegisterView extends StatelessWidget {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    // Use the unified AuthView but start in signup mode
    return const AuthView(initialMode: false);
  }
}
