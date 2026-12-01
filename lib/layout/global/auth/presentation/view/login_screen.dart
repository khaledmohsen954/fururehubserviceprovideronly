import 'package:material_ui/material_ui.dart';

import 'widget/auth_header.dart';
import 'widget/credentials_section.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext c) => const Scaffold(
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthHeader(),
          Expanded(child: CredentialsSection()),
        ],
      ),
    ),
  );
}
