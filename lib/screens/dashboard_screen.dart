import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/pb_client.dart';
import '../core/theme.dart';
import '../state/auth_notifier.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _dogs = 0;
  int _comps = 0;
  int _groups = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final dogs = await pb.collection('dogs').getList(perPage: 1);
      final comps = await pb.collection('competitions').getList(perPage: 1);
      final groups = await pb.collection('groups').getList(perPage: 1);
      if (!mounted) return;
      setState(() {
        _dogs = dogs.totalItems;
        _comps = comps.totalItems;
        _groups = groups.totalItems;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthNotifier>().user;
    final cards = [
      ('Собак', '$_dogs', Icons.pets),
      ('Соревнований', '$_comps', Icons.emoji_events),
      ('Групп обучения', '$_groups', Icons.school),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Кинологический клуб',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Здравствуйте, ${user?.fullName ?? 'гость'}',
            style: const TextStyle(color: AppTheme.textMuted),
          ),
          const SizedBox(height: 24),
          if (_loading)
            const Center(
                child: CircularProgressIndicator(color: AppTheme.accent))
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth < 600
                    ? 1
                    : constraints.maxWidth < 1100
                        ? 2
                        : 3;
                final width =
                    (constraints.maxWidth - (columns - 1) * 16) / columns;
                return Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    for (final (title, value, icon) in cards)
                      SizedBox(
                        width: width,
                        child: GlassCard(
                          child: Row(
                            children: [
                              Icon(icon, color: AppTheme.accent, size: 32),
                              const SizedBox(width: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(title,
                                      style: const TextStyle(
                                          color: AppTheme.textMuted)),
                                  const SizedBox(height: 4),
                                  Text(value,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineSmall),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}