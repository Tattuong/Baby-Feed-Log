import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/feed_log.dart';
import '../../providers/feed_provider.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/app_ui.dart';
import 'home_screen.dart';

class AddLogScreen extends StatefulWidget {
  final FeedLogType type;
  final FeedLog? existing;

  const AddLogScreen({super.key, required this.type, this.existing});

  @override
  State<AddLogScreen> createState() => _AddLogScreenState();
}

class _AddLogScreenState extends State<AddLogScreen> {
  late DateTime _timestamp;
  late DateTime? _sleepEnd;
  int? _amountMl;
  FeedSide _feedSide = FeedSide.bottle;
  DiaperType _diaperType = DiaperType.wet;
  double? _weightKg;
  final _notesCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _timestamp = e.timestamp;
      _sleepEnd = e.sleepEnd;
      _amountMl = e.amountMl;
      _feedSide = e.feedSide ?? FeedSide.bottle;
      _diaperType = e.diaperType ?? DiaperType.wet;
      _weightKg = e.weightKg;
      if (_amountMl != null) _amountCtrl.text = '$_amountMl';
      if (_weightKg != null) _weightCtrl.text = '$_weightKg';
      _notesCtrl.text = e.notes ?? '';
    } else {
      _timestamp = DateTime.now();
      _sleepEnd = widget.type == FeedLogType.sleep ? DateTime.now().add(const Duration(hours: 1)) : null;
    }
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    _amountCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime({required bool isEnd}) async {
    final initial = isEnd ? (_sleepEnd ?? DateTime.now()) : _timestamp;
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(initial));
    if (time == null || !mounted) return;
    final picked = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    setState(() {
      if (isEnd) {
        _sleepEnd = picked;
      } else {
        _timestamp = picked;
      }
    });
  }

  Future<void> _save() async {
    final feed = context.read<FeedProvider>();
    final babyId = feed.activeBabyId;

    if (widget.type == FeedLogType.feed) {
      _amountMl = int.tryParse(_amountCtrl.text.trim());
    }
    if (widget.type == FeedLogType.weight) {
      _weightKg = double.tryParse(_weightCtrl.text.trim().replaceAll(',', '.'));
      if (_weightKg == null || _weightKg! <= 0) {
        AppToast.show(context, title: AppStrings.t(context, 'weightKg'));
        return;
      }
    }

    final log = (_isEditing ? widget.existing! : newLog(widget.type, babyId)).copyWith(
      timestamp: _timestamp,
      amountMl: widget.type == FeedLogType.feed ? _amountMl : null,
      feedSide: widget.type == FeedLogType.feed ? _feedSide : null,
      sleepEnd: widget.type == FeedLogType.sleep ? _sleepEnd : null,
      diaperType: widget.type == FeedLogType.diaper ? _diaperType : null,
      weightKg: widget.type == FeedLogType.weight ? _weightKg : null,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    );

    await saveLog(context, log, isNew: !_isEditing);
    if (!mounted) return;
    AppToast.show(context, title: AppStrings.t(context, 'logSaved'));
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.t(context, 'deleteLog')),
        content: Text(AppStrings.t(context, 'deleteLogConfirm')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(AppStrings.t(context, 'cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(AppStrings.t(context, 'delete'))),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    await context.read<FeedProvider>().deleteLog(widget.existing!.id);
    if (!mounted) return;
    AppToast.show(context, title: AppStrings.t(context, 'logDeleted'));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final typeName = AppStrings.t(context, widget.type.nameKey);
    final title = AppStrings.t(context, _isEditing ? 'editLogTitle' : 'addLogTitle', {'type': typeName});

    return AppFormScreen(
      title: title,
      saveLabel: AppStrings.t(context, 'saveLog'),
      onSave: _save,
      appBarActions: _isEditing
          ? [
              IconButton(onPressed: _delete, icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error)),
            ]
          : null,
      children: [
        _TimeRow(
          label: widget.type == FeedLogType.sleep ? AppStrings.t(context, 'sleepStart') : AppStrings.t(context, 'logTime'),
          value: '${AppStrings.formatDate(_timestamp)} ${AppStrings.formatTime(_timestamp)}',
          onTap: () => _pickTime(isEnd: false),
        ),
        if (widget.type == FeedLogType.feed) ...[
          const SizedBox(height: 16),
          TextField(
            controller: _amountCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(labelText: AppStrings.t(context, 'amountMl')),
            onChanged: (v) => _amountMl = int.tryParse(v),
          ),
          const SizedBox(height: 16),
          Text(AppStrings.t(context, 'feedSide'), style: AppTypography.labelBold(size: 13)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: FeedSide.values.map((s) {
              return ChoiceChip(
                label: Text(AppStrings.t(context, s.nameKey)),
                selected: _feedSide == s,
                onSelected: (_) => setState(() => _feedSide = s),
              );
            }).toList(),
          ),
        ],
        if (widget.type == FeedLogType.sleep) ...[
          const SizedBox(height: 16),
          _TimeRow(
            label: AppStrings.t(context, 'sleepEnd'),
            value: _sleepEnd != null ? '${AppStrings.formatDate(_sleepEnd!)} ${AppStrings.formatTime(_sleepEnd!)}' : '—',
            onTap: () => _pickTime(isEnd: true),
          ),
        ],
        if (widget.type == FeedLogType.diaper) ...[
          const SizedBox(height: 16),
          Text(AppStrings.t(context, 'diaperType'), style: AppTypography.labelBold(size: 13)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: DiaperType.values.map((d) {
              return ChoiceChip(
                label: Text(AppStrings.t(context, d.nameKey)),
                selected: _diaperType == d,
                onSelected: (_) => setState(() => _diaperType = d),
              );
            }).toList(),
          ),
        ],
        if (widget.type == FeedLogType.weight) ...[
          const SizedBox(height: 16),
          TextField(
            controller: _weightCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: AppStrings.t(context, 'weightKg')),
            onChanged: (v) => _weightKg = double.tryParse(v.replaceAll(',', '.')),
          ),
        ],
        const SizedBox(height: 16),
        TextField(
          controller: _notesCtrl,
          maxLines: 2,
          decoration: InputDecoration(
            labelText: AppStrings.t(context, 'logNotes'),
            hintText: AppStrings.t(context, 'logNotesHint'),
          ),
        ),
      ],
    );
  }
}

class _TimeRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _TimeRow({required this.label, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(child: Text(label, style: AppTypography.labelBold(size: 13))),
            Text(value, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
            const SizedBox(width: 4),
            const Icon(Icons.schedule_rounded, size: 18, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}
