import 'package:flutter/material.dart';
import 'package:milktea_shop/models/item_option.dart';
import 'package:milktea_shop/utils/number_formatter.dart';

class OptionGroupWidget extends StatelessWidget {
  final List<OptionGroup> optionGroups;
  final Function(int groupIndex, int optionIndex) onOptionChanged;

  const OptionGroupWidget({
    super.key,
    required this.optionGroups,
    required this.onOptionChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: optionGroups.map((group) {
        int groupIndex = optionGroups.indexOf(group);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tiêu đề nhóm (VD: Kích cỡ, Topping)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              child: RichText(
                text: TextSpan(
                  text: group.title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                  children: [
                    if (group.isRequired)
                      const TextSpan(
                        text: ' *',
                        style: TextStyle(color: Colors.red),
                      ),
                    if (group.isRequired)
                      TextSpan(
                        text: ' (Bắt buộc)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.normal,
                          color: Colors.grey[600],
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Danh sách tùy chọn
            ...group.options.map((option) {
              int optionIndex = group.options.indexOf(option);
              final priceText = option.price > 0
                  ? ' (+${NumberFormatter.formatCurrency(option.price)}đ)'
                  : '';

              // Xử lý hiển thị Radio hoặc Checkbox
              if (group.isSingleChoice) {
                return RadioListTile<bool>(
                  title: Text('${option.name}$priceText'),
                  value: true,
                  // Logic để Radio hoạt động: so sánh xem option hiện tại có đang selected không
                  groupValue: option.isSelected ? true : null,
                  activeColor: Theme.of(context).primaryColor,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  // Khi bấm vào thì gọi hàm callback báo cho cha
                  onChanged: (val) => onOptionChanged(groupIndex, optionIndex),
                );
              } else {
                return CheckboxListTile(
                  title: Text('${option.name}$priceText'),
                  value: option.isSelected,
                  activeColor: Theme.of(context).primaryColor,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  controlAffinity:
                      ListTileControlAffinity.leading, // Checkbox nằm bên trái
                  onChanged: (val) => onOptionChanged(groupIndex, optionIndex),
                );
              }
            }),
            const Divider(height: 24),
          ],
        );
      }).toList(),
    );
  }
}
