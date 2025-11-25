import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';

class PrimaryDropdown extends StatelessWidget {
  PrimaryDropdown({
    super.key,
    this.label,
    this.hint,
    this.description,
    this.value,
    this.items = const [],
    this.disabled = false,
    this.onChanged,
    this.action,
    this.itemDisabledPredicate,
    this.validator,
    this.contentPadding,
    this.isSearchable = true,
    this.isFilled = false,
  });

  final String? label;
  final String? description;
  final String? value;
  final List<String> items;
  final bool disabled;
  final String? hint;
  final ValueChanged<String?>? onChanged;
  final bool Function(String?)? itemDisabledPredicate;
  final Widget? action;
  final FormFieldValidator<String>? validator;
  final EdgeInsetsGeometry? contentPadding;
  final TextEditingController textController = TextEditingController();
  final bool isSearchable;
  final bool isFilled;

  @override
  Widget build(final BuildContext context) {
    String? valueCheck;
    if (value == "") {
      valueCheck = null;
    } else {
      valueCheck = value;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (label != null)
              Text(
                label ?? "",
                style: const TextStyle(
                  fontSize: 16,
                ),
              ),
            const SizedBox(width: 2),
            if (description != null)
              Tooltip(
                message: description ??
                    '${AppStrrings.thisIsAnAnnotationTooltipFor} ${label?.replaceAll('*', '')}',
                child: const Icon(
                  Icons.info_outline,
                  color: Colors.black,
                  size: 16,
                ),
              ),
            if (action != null) ...[
              const Spacer(),
              action!,
            ],
          ],
        ),
        const SizedBox(height: 4),
        IgnorePointer(
          ignoring: disabled,
          child: DropdownButtonFormField2<String>(
            validator: validator,
            value: valueCheck,
            isExpanded: true,
            decoration: InputDecoration(
              contentPadding: contentPadding,
              floatingLabelBehavior: FloatingLabelBehavior.never,
              labelText: hint ??
                  '${AppStrrings.select} ${label != null ? label?.replaceAll('*', '') : ""}',
              border: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              filled: isFilled ? isFilled : disabled,
              fillColor: isFilled ? Colors.white : const Color(0xFFF5F5F5),
              focusColor: Colors.white,
              hoverColor: Colors.white,
              isDense: true,
            ),
            items: items
                .map(
                  (final item) => DropdownMenuItem<String>(
                    value: item,
                    enabled: !(itemDisabledPredicate?.call(item) ?? false),
                    child: Opacity(
                      opacity: (itemDisabledPredicate?.call(item) ?? false
                          ? 0.5
                          : 1.0),
                      child: Text(item),
                    ),
                  ),
                )
                .toList(),
            dropdownSearchData: isSearchable
                ? DropdownSearchData(
                    searchController: textController,
                    searchInnerWidgetHeight: 50,
                    searchInnerWidget: Container(
                      height: 50,
                      padding: const EdgeInsets.only(
                        top: 8,
                        bottom: 4,
                        right: 8,
                        left: 8,
                      ),
                      child: TextFormField(
                        expands: true,
                        maxLines: null,
                        controller: textController,
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          hintText: AppStrrings.searchAvailableOptions,
                          hintStyle: const TextStyle(fontSize: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          prefixIcon: Padding(
                            padding: const EdgeInsets.only(left: 12, right: 2),
                            child: Icon(
                              Icons.search,
                              size: 16,
                              color: Colors.grey,
                            ),
                          ),
                          prefixIconConstraints: const BoxConstraints(
                            minWidth: 24,
                            minHeight: 24,
                          ),
                        ),
                      ),
                    ),
                    searchMatchFn: (final item, final searchValue) {
                      return item.value
                          .toString()
                          .toLowerCase()
                          .contains(searchValue.toLowerCase());
                    },
                  )
                : null,
            //This to clear the search value when you close the menu
            onMenuStateChange: isSearchable
                ? (final isOpen) {
                    if (!isOpen) {
                      textController.clear();
                    }
                  }
                : null,
            dropdownStyleData:
                const DropdownStyleData(maxHeight: 300, offset: Offset(0, -10)),
            buttonStyleData: ButtonStyleData(
              width: double.infinity,
              overlayColor: WidgetStateProperty.all(Colors.transparent),
            ),
            onChanged: onChanged ?? (final value) {},
          ),
        ),
      ],
    );
  }
}
