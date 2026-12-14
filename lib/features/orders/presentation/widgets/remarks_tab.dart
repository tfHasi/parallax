import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/timeline_item.dart';
import '../../data/order_model.dart';

/// Shows remark entries and the existing add-remark form.
class RemarksTab extends StatelessWidget {
  const RemarksTab({
    required this.remarks,
    required this.controller,
    required this.isAdding,
    required this.onChanged,
    required this.onAdd,
    super.key,
  });

  final List<Remark> remarks;
  final TextEditingController controller;
  final bool isAdding;
  final ValueChanged<String> onChanged;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: remarks.isEmpty
              ? Center(
                  child: Text(
                    'Nothing here yet',
                    style: AppTextStyles.emptyDialog,
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  itemCount: remarks.length,
                  itemBuilder: (context, index) => TimelineItem(
                    isLast: index == remarks.length - 1,
                    child: _RemarkDetails(remark: remarks[index]),
                  ),
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  decoration: const InputDecoration(
                    labelText: 'Add a remark',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: isAdding || controller.text.trim().isEmpty
                    ? null
                    : onAdd,
                child: isAdding
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Add'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Renders the five fields belonging to one remark entry.
class _RemarkDetails extends StatelessWidget {
  const _RemarkDetails({required this.remark});

  final Remark remark;

  @override
  Widget build(BuildContext context) {
    final tags = remark.tags.isEmpty
        ? 'No Specified Tags'
        : remark.tags.join(', ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          _RemarkRow(
            label: 'Remarked By',
            value: Text(remark.remarkedBy, style: AppTextStyles.remarkText),
          ),
          _RemarkRow(
            label: 'Remark',
            value: Text(remark.remark, style: AppTextStyles.remarkText),
          ),
          _RemarkRow(
            label: 'Tags',
            value: Container(
              constraints: const BoxConstraints(minHeight: 19),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.tagBg,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(tags, style: AppTextStyles.remarkTag),
            ),
          ),
          _RemarkRow(
            label: 'Remark Date',
            value: Text(remark.date, style: AppTextStyles.remarkText),
          ),
          _RemarkRow(
            label: 'Read By',
            value: Text('${remark.readBy}', style: AppTextStyles.remarkText),
          ),
        ],
      ),
    );
  }
}

/// Aligns a remark field label with its value.
class _RemarkRow extends StatelessWidget {
  const _RemarkRow({required this.label, required this.value});

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(label, style: AppTextStyles.remarkText),
          ),
          Text(':', style: AppTextStyles.remarkText),
          const SizedBox(width: 8),
          Expanded(child: value),
        ],
      ),
    );
  }
}
