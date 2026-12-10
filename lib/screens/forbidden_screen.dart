import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/theme.dart';

class ForbiddenScreen extends StatelessWidget {
  const ForbiddenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Center(
        child: GlassCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 64, color: AppTheme.danger),
              const SizedBox(height: 16),
              const Text('Доступ запрещён',
                  style: TextStyle(
                      fontSize: 22, color: AppTheme.accent)),
              const SizedBox(height: 8),
              const Text('У вашей роли нет прав на этот раздел',
                  style: TextStyle(color: AppTheme.textMuted)),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => context.go('/'),
                child: const Text('На главную'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}