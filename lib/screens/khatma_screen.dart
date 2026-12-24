import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rafiq_alwird/core/app_theme.dart';
import 'package:rafiq_alwird/screens/auth_screen.dart';

class KhatmaScreen extends StatefulWidget {
  const KhatmaScreen({super.key});

  @override
  State<KhatmaScreen> createState() => _KhatmaScreenState();
}

class _KhatmaScreenState extends State<KhatmaScreen> {
  final _client = Supabase.instance.client;
  List<dynamic> _khatmas = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_client.auth.currentUser == null) return;
    setState(() => _loading = true);
    final res = await _client
        .from('shared_khatmas')
        .select()
        .order('created_at', ascending: false);
    if (mounted)
      setState(() {
        _khatmas = res as List;
        _loading = false;
      });
  }

  Future<void> _create() async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('ختمة جماعية جديدة'),
          content: TextField(
            controller: ctrl,
            decoration: const InputDecoration(hintText: 'اسم الختمة'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('إنشاء'),
            ),
          ],
        ),
      ),
    );
    if (ok != true || ctrl.text.trim().isEmpty) return;
    final user = _client.auth.currentUser;
    if (user == null) return;
    await _client.from('users').upsert({
      'id': user.id,
      'display_name': user.email?.split('@').first ?? 'مستخدم',
    });
    await _client.from('shared_khatmas').insert({
      'creator_id': user.id,
      'title': ctrl.text.trim(),
      'invite_code': 'RW${1000 + Random().nextInt(9000)}',
    });
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final user = _client.auth.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'الختمات الجماعية',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.emerald,
          ),
        ),
      ),
      floatingActionButton: user == null
          ? null
          : FloatingActionButton.extended(
              onPressed: _create,
              backgroundColor: AppTheme.emerald,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('ختمة جديدة'),
            ),
      body: user == null
          ? Center(
              child: ElevatedButton.icon(
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const Directionality(
                        textDirection: TextDirection.rtl,
                        child: AuthScreen(),
                      ),
                    ),
                  );
                  if (mounted) {
                    setState(() {});
                    _load();
                  }
                },
                icon: const Icon(Icons.login),
                label: const Text('سجّل دخولك لإنشاء ختمة جماعية'),
              ),
            )
          : _loading
          ? const Center(child: CircularProgressIndicator())
          : _khatmas.isEmpty
          ? const Center(child: Text('لا توجد ختمات بعد، اضغط "ختمة جديدة".'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _khatmas.length,
              itemBuilder: (c, i) {
                final k = _khatmas[i] as Map;
                return Card(
                  color: AppTheme.emerald,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: ListTile(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => Directionality(
                          textDirection: TextDirection.rtl,
                          child: KhatmaDetailScreen(khatma: k),
                        ),
                      ),
                    ),
                    leading: const Icon(
                      Icons.groups,
                      color: AppTheme.goldAccent,
                    ),
                    title: Text(
                      '${k['title']}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      'كود الدعوة: ${k['invite_code']}',
                      style: const TextStyle(color: AppTheme.goldAccent),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class KhatmaDetailScreen extends StatefulWidget {
  final Map khatma;
  const KhatmaDetailScreen({super.key, required this.khatma});

  @override
  State<KhatmaDetailScreen> createState() => _KhatmaDetailScreenState();
}

class _KhatmaDetailScreenState extends State<KhatmaDetailScreen> {
  final _client = Supabase.instance.client;
  final Map<int, Map> _juzMap = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await _client
        .from('khatma_participants')
        .select()
        .eq('khatma_id', widget.khatma['id']);
    _juzMap.clear();
    for (final row in (res as List)) {
      final m = row as Map;
      _juzMap[m['juz_number'] as int] = m;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _tap(int juz) async {
    final user = _client.auth.currentUser;
    if (user == null) return;
    final rec = _juzMap[juz];
    if (rec == null) {
      await _client.from('users').upsert({
        'id': user.id,
        'display_name': user.email?.split('@').first ?? 'مستخدم',
      });
      await _client.from('khatma_participants').insert({
        'khatma_id': widget.khatma['id'],
        'user_id': user.id,
        'juz_number': juz,
        'is_completed': false,
      });
    } else if (rec['user_id'] == user.id) {
      final done = (rec['is_completed'] as bool?) ?? false;
      await _client
          .from('khatma_participants')
          .update({'is_completed': !done})
          .eq('id', rec['id']);
    }
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final uid = _client.auth.currentUser?.id;
    final code = '${widget.khatma['invite_code']}';
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.khatma['title']}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.emerald,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: code));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text('تم نسخ الكود: $code')));
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: 30,
              itemBuilder: (c, i) {
                final juz = i + 1;
                final r = _juzMap[juz];
                final done = (r?['is_completed'] as bool?) ?? false;
                final mine = r != null && r['user_id'] == uid;
                return GestureDetector(
                  onTap: () => _tap(juz),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: done
                          ? AppTheme.goldAccent
                          : (mine
                                ? AppTheme.emerald
                                : (r != null ? Colors.grey : Colors.white)),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppTheme.emerald.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      '$juz',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: (done || mine || r != null)
                            ? Colors.white
                            : AppTheme.emerald,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
