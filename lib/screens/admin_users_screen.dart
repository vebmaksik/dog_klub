import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:kennel_club/core/api_exceptions.dart';
import 'package:provider/provider.dart';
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
      final r = await context.read<Dio>().get('/users', queryParameters: {
        'size': 100,
      });
      final data = r.data as Map<String, dynamic>;
      _items = (data['items'] as List)
          .whereType<Map<String, dynamic>>()
          .map(User.fromJson)
          .toList();
    } on DioException catch (e) {
      if (e.error is ApiException) {
        _error = (e.error as ApiException).message;
      } else {
        _error = 'Ошибка загрузки: ${e.message}';
      }
    } catch (e) {
      _error = 'Неизвестная ошибка: $e';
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
                          Text('${u.username} · ${u.email}',
                              style: const TextStyle(color: AppTheme.textMuted)),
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