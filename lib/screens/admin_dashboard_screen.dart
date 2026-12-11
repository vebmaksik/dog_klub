import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/pb_client.dart';
import '../core/theme.dart';
import '../models/user.dart';
import '../state/auth_notifier.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool _loading = true;
  String? _error;
  List<_CompStat> _stats = [];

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
      final comps = await pb.collection('competitions').getFullList(sort: '-date');
      final stats = comps.map((c) {
        final rawParticipants = c.data['participants'];
        final participants = rawParticipants is List ? rawParticipants : [];
        
        // Безопасный парсинг даты
        DateTime parsedDate = DateTime.now();
        final dateStr = c.getStringValue('date');
        if (dateStr.isNotEmpty) {
          parsedDate = DateTime.tryParse(dateStr) ?? DateTime.now();
        }

        return _CompStat(
          title: c.getStringValue('title'),
          date: parsedDate,
          dogs: participants.length,
        );
      }).toList();
      
      if (!mounted) return;
      setState(() {
        _stats = stats;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthNotifier>().user;
    if (user == null || user.role != UserRole.admin) {
      return const Center(child: Text('Доступ запрещён'));
    }
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.accent));
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, style: const TextStyle(color: AppTheme.danger)),
            const SizedBox(height: 12),
            FilledButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh),
                label: const Text('Повторить')),
          ],
        ),
      );
    }
    if (_stats.isEmpty) {
      return const Center(
          child: Text('Нет соревнований', style: TextStyle(color: AppTheme.textMuted)));
    }

    final maxY = _stats.map((e) => e.dogs).fold(1, (a, b) => a > b ? a : b).toDouble();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Собаки по соревнованиям',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          GlassCard(
            child: AspectRatio(
              aspectRatio: 1.6,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxY * 1.2,
                  barGroups: _stats.asMap().entries.map((e) {
                    final idx = e.key;
                    final s = e.value;
                    return BarChartGroupData(
                      x: idx,
                      barRods: [
                        BarChartRodData(
                          toY: s.dogs.toDouble(),
                          width: 18,
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4)),
                          color: AppTheme.accent,
                          label: BarChartRodLabel(
                            text: '${s.dogs}',
                            style: const TextStyle(fontSize: 10),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 60,
                        getTitlesWidget: (value, meta) {
                          final i = value.toInt();
                          if (i < 0 || i >= _stats.length) {
                            return const SizedBox.shrink();
                          }
                          final d = _stats[i].date;
                          return SideTitleWidget(
                            meta: meta,
                            child: Text(
                              '${d.day.toString().padLeft(2, '0')}.'
                              '${d.month.toString().padLeft(2, '0')}',
                              style: const TextStyle(fontSize: 10),
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: const FlGridData(show: true, drawVerticalLine: false),
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          for (final s in _stats)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.title,
                              style: Theme.of(context).textTheme.titleMedium),
                          Text(
                            '${s.date.day.toString().padLeft(2, '0')}.'
                            '${s.date.month.toString().padLeft(2, '0')}.'
                            '${s.date.year}',
                            style: const TextStyle(color: AppTheme.textMuted),
                          ),
                        ],
                      ),
                    ),
                    Chip(label: Text('${s.dogs} собак')),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CompStat {
  final String title;
  final DateTime date;
  final int dogs;
  _CompStat({required this.title, required this.date, required this.dogs});
}