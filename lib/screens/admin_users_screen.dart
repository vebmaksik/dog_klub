import 'package:flutter/material.dart';
import '../core/pb_client.dart';
import '../core/theme.dart';
import '../models/user.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  List<User> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final records = await pb.collection('users').getList(perPage: 100);
      if (!mounted) return;
      setState(() {
        _items = records.items.map(User.fromRecord).toList();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Ошибка загрузки: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Пользователи',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          if (_loading)
            const Center(
                child: CircularProgressIndicator(color: AppTheme.accent))
          else if (_error != null)
            Text(_error!, style: const TextStyle(color: AppTheme.danger))
          else if (_items.isEmpty)
            const Text('Пользователей нет',
                style: TextStyle(color: AppTheme.textMuted))
          else
            for (final u in _items)
              GlassCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(u.fullName,
                              style: Theme.of(context).textTheme.titleMedium),
                          Text(
                              '${u.username ?? '—'} · ${u.email}',
                              style:
                                  const TextStyle(color: AppTheme.textMuted)),
                        ],
                      ),
                    ),
                    Chip(label: Text(u.role.label)),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}