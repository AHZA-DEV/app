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
  final _formKey = GlobalKey<FormState>();

  String _iconKey = 'check';
  int _colorIndex = 0;
  HabitCategory _category = HabitCategory.kesehatan;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _nameCtrl.text = e.name;
      _descCtrl.text = e.description ?? '';
      _iconKey = e.iconKey;
      _colorIndex = e.colorIndex;
      _category = HabitCategory.fromName(e.category);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final notifier = ref.read(habitListProvider.notifier);
    final name = _nameCtrl.text.trim();
    final desc = _descCtrl.text.trim();
    if (widget.existing == null) {
      await notifier.create(
        name: name,
        iconKey: _iconKey,
        colorIndex: _colorIndex,
        category: _category.name,
        description: desc.isEmpty ? null : desc,
      );
    } else {
      final updated = widget.existing!.copyWith(
        name: name,
        iconKey: _iconKey,
        colorIndex: _colorIndex,
        category: _category.name,
        description: desc.isEmpty ? null : desc,
      );
      await notifier.update(updated);
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _pickIcon() async {
    final picked =
        await IconPickerSheet.show(context, selected: _iconKey);
    if (picked != null) setState(() => _iconKey = picked);
  }

  @override
  Widget build(BuildContext context) {
    final color = AppColors.habitColors[_colorIndex];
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
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withValues(alpha: 0.75)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(HabitIcons.get(_iconKey),
                        color: Colors.white, size: 30),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      _nameCtrl.text.isEmpty
                          ? 'Nama Habit'
                          : _nameCtrl.text,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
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
                hintText: 'Contoh: Olahraga 30 menit',
                border: OutlineInputBorder(),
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
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 20),
            const Text('Kategori',
                style: TextStyle(fontWeight: FontWeight.w700)),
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
                          ? AppColors.primary.withValues(alpha: 0.15)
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
                              fontWeight: FontWeight.w600,
                              color: selected ? AppColors.primary : null,
                            )),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            const Text('Warna',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            ColorPickerRow(
              selectedIndex: _colorIndex,
              onChanged: (i) => setState(() => _colorIndex = i),
            ),
            const SizedBox(height: 20),
            const Text('Ikon',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            InkWell(
              onTap: _pickIcon,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(HabitIcons.get(_iconKey), color: color),
                    const SizedBox(width: 12),
                    const Expanded(child: Text('Pilih ikon habit')),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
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
