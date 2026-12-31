// import 'package:flutter/material.dart';
import 'package:material_ui/material_ui.dart';

class LockScreen extends StatelessWidget {
  final VoidCallback onUnlock;
  const LockScreen({super.key, required this.onUnlock});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.lock_outline,
                size: 64,
                color: Color(0xFF9AA4FF),
              ),
              const SizedBox(height: 16),
              Text(
                "Vellio is Locked",
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                "Authenticate to access your account",
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: onUnlock,
                icon: const Icon(Icons.fingerprint),
                label: const Text("Unlock"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
