import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/habit_categories.dart';
import '../../../core/constants/habit_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/habit.dart';
import '../../providers/habit_provider.dart';
import '../../widgets/pickers.dart';

class AddHabitScreen extends ConsumerStatefulWidget {
  final Habit? existing;
  const AddHabitScreen({super.key, this.existing});

  @override
  ConsumerState<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends ConsumerState<AddHabitScreen> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _targetCtrl = TextEditingController();
  final _unitCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String _iconKey = 'check';
  HabitCategory _category = HabitCategory.kesehatan;
  bool _hasTarget = false;

  static const List<String> _commonUnits = [
    'gelas',
    'menit',
    'halaman',
    'kali',
    'ml',
    'km',
    'jam',
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _nameCtrl.text = e.name;
      _descCtrl.text = e.description ?? '';
      _iconKey = e.iconKey;
      _category = HabitCategory.fromName(e.category);
      _hasTarget = e.hasTarget;
      _targetCtrl.text = e.targetValue?.toString() ?? '';
      _unitCtrl.text = e.targetUnit ?? '';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _targetCtrl.dispose();
    _unitCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final notifier = ref.read(habitListProvider.notifier);
    final name = _nameCtrl.text.trim();
    final desc = _descCtrl.text.trim();
    final targetVal = _hasTarget ? int.tryParse(_targetCtrl.text.trim()) : null;
    final targetUnit =
        _hasTarget && _unitCtrl.text.trim().isNotEmpty ? _unitCtrl.text.trim() : null;

    if (widget.existing == null) {
      await notifier.create(
        name: name,
        iconKey: _iconKey,
        colorIndex: 0,
        category: _category.name,
        description: desc.isEmpty ? null : desc,
        hasTarget: _hasTarget && targetVal != null,
        targetValue: targetVal,
        targetUnit: targetUnit,
      );
    } else {
      final updated = widget.existing!.copyWith(
        name: name,
        iconKey: _iconKey,
        category: _category.name,
        description: desc.isEmpty ? null : desc,
        hasTarget: _hasTarget && targetVal != null,
        targetValue: targetVal,
        targetUnit: targetUnit,
      );
      await notifier.update(updated);
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _pickIcon() async {
    final picked = await IconPickerSheet.show(context, selected: _iconKey);
    if (picked != null) setState(() => _iconKey = picked);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Habit' : 'Habit Baru'),
        actions: [
          if (isEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Hapus Habit?'),
                    content: const Text(
                        'Habit akan dinonaktifkan. Histori presensi tetap tersimpan.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Batal'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Hapus',
                            style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
                if (ok == true) {
                  await ref
                      .read(habitListProvider.notifier)
                      .delete(widget.existing!.id);
                  if (context.mounted) Navigator.of(context).pop();
                }
              },
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Preview
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primaryMid, AppColors.primary],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(HabitIcons.get(_iconKey),
                        color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _nameCtrl.text.isEmpty ? 'Nama Habit' : _nameCtrl.text,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                        if (_hasTarget && _targetCtrl.text.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Target: ${_targetCtrl.text} ${_unitCtrl.text}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondaryLight,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Habit',
                hintText: 'Contoh: Minum Air Putih',
              ),
              onChanged: (_) => setState(() {}),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descCtrl,
              decoration: const InputDecoration(
                labelText: 'Deskripsi (opsional)',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 20),
            const Text('Kategori',
                style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: HabitCategory.values.map((c) {
                final selected = c == _category;
                return GestureDetector(
                  onTap: () => setState(() => _category = c),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primary.withValues(alpha: 0.12)
                          : Colors.grey.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected ? AppColors.primary : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(c.emoji),
                        const SizedBox(width: 6),
                        Text(c.label,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? AppColors.primaryDark
                                  : AppColors.textPrimaryLight,
                            )),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            const Text('Ikon',
                style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            InkWell(
              onTap: _pickIcon,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.25)),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(HabitIcons.get(_iconKey), color: AppColors.primary),
                    const SizedBox(width: 12),
                    const Expanded(child: Text('Pilih ikon habit')),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Target switch
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text('Pakai Target?',
                                style: TextStyle(
                                    fontWeight: FontWeight.w800, fontSize: 15)),
                            SizedBox(height: 2),
                            Text(
                              'Kalau aktif, setiap tap fingerprint naikkan counter (contoh: 1 dari 8 gelas)',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondaryLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _hasTarget,
                        activeThumbColor: AppColors.primary,
                        onChanged: (v) => setState(() => _hasTarget = v),
                      ),
                    ],
                  ),
                  if (_hasTarget) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: _targetCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Jumlah',
                              hintText: '8',
                            ),
                            onChanged: (_) => setState(() {}),
                            validator: (v) {
                              if (!_hasTarget) return null;
                              if (v == null || v.trim().isEmpty) {
                                return 'Wajib diisi';
                              }
                              final n = int.tryParse(v.trim());
                              if (n == null || n <= 0) return 'Angka > 0';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            controller: _unitCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Satuan',
                              hintText: 'gelas, menit, ...',
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _commonUnits.map((u) {
                        return GestureDetector(
                          onTap: () {
                            _unitCtrl.text = u;
                            setState(() {});
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Text(
                              u,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: Text(isEdit ? 'Simpan Perubahan' : 'Tambah Habit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
