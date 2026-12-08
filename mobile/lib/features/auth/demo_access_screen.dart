import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../dashboard/dashboard_screen.dart';

/// Presentation-only access screen. It never authenticates or sends data.
class DemoAccessScreen extends StatefulWidget {
  const DemoAccessScreen({super.key});

  @override
  State<DemoAccessScreen> createState() => _DemoAccessScreenState();
}

class _DemoAccessScreenState extends State<DemoAccessScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  bool _creatingAccount = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(width < 400 ? 20 : 28),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: CircleAvatar(
                            radius: 28,
                            backgroundColor: AppTheme.graphite,
                            child: Icon(Icons.alt_route_rounded,
                                color: AppTheme.lime, size: 30),
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          'Roads that work for everyone.',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 7),
                        const Text(
                            'Report road damage and follow repair progress in your community.'),
                        const SizedBox(height: 24),
                        if (_creatingAccount) ...[
                          TextFormField(
                            controller: _name,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Full name',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (value) =>
                                value == null || value.trim().length < 2
                                    ? 'Enter your name'
                                    : null,
                          ),
                          const SizedBox(height: 12),
                        ],
                        TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                          decoration: const InputDecoration(
                            labelText: 'Email address',
                            prefixIcon: Icon(Icons.mail_outline),
                          ),
                          validator: (value) =>
                              value == null || !value.trim().contains('@')
                                  ? 'Enter a valid email address'
                                  : null,
                        ),
                        const SizedBox(height: 17),
                        FilledButton(
                          onPressed: _continue,
                          child: Text(_creatingAccount
                              ? 'Create demo profile'
                              : 'Continue'),
                        ),
                        TextButton(
                          onPressed: () => setState(
                              () => _creatingAccount = !_creatingAccount),
                          child: Text(_creatingAccount
                              ? 'Already have a profile? Sign in'
                              : 'New here? Create a profile'),
                        ),
                        const Divider(height: 26),
                        OutlinedButton.icon(
                          onPressed: _openDemo,
                          icon: const Icon(Icons.explore_outlined),
                          label: const Text('Explore without signing in'),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Demo access only. No account is created and no information is sent.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;
    _openDemo();
  }

  void _openDemo() => Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const DashboardScreen()),
      );
}
