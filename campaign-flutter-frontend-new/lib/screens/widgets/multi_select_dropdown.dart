import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';

class MultiSelectDropdown extends StatefulWidget {
  MultiSelectDropdown({
    super.key,
    required this.label,
    this.description,
    this.items = const [],
    this.selectedItems = const [],
    this.disabled = false,
    this.onChanged,
    this.action,
    this.itemDisabledPredicate,
    this.validator,
    this.color,
    this.menuItemHeight = 40,
    this.showToolTip = true,
    this.autoValidateMode,
    this.maxlines = 1,
    this.isSearchable = true,
  });
  final String label;
  final String? description;
  final List<String> items;
  final List<String> selectedItems;
  final bool disabled;
  final ValueChanged<String?>? onChanged;
  final bool Function(String?)? itemDisabledPredicate;
  final Color? color;
  final double menuItemHeight;
  final bool showToolTip;
  final int maxlines;
  final TextEditingController textController = TextEditingController();

  final Widget? action;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode? autoValidateMode;
  final bool isSearchable;

  @override
  State<MultiSelectDropdown> createState() => _MultiSelectDropdownState();
}

class _MultiSelectDropdownState extends State<MultiSelectDropdown> {
  List<String> selectedItems = [];
  @override
  void initState() {
    selectedItems = List.from(widget.selectedItems);
    super.initState();
  }

  @override
  void didUpdateWidget(covariant final MultiSelectDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Force refresh if selectedItems changed
    if (!_areListsEqual(widget.selectedItems, oldWidget.selectedItems)) {
      setState(() {
        selectedItems = List.from(widget.selectedItems);
      });
    }
  }

  bool _areListsEqual(final List<String> a, final List<String> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  Widget build(final BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              widget.label,
              style: const TextStyle(
                fontSize: 16,
              ),
            ),
            const SizedBox(width: 2),
            widget.showToolTip
                ? Tooltip(
                    message: widget.description ??
                        '${AppStrrings.thisIsAnAnnotationTooltipFor} ${widget.label}',
                    child: const Icon(
                      Icons.info_outline,
                      color: Colors.black,
                      size: 16,
                    ),
                  )
                : const Offstage(),
            if (widget.action != null) ...[
              const Spacer(),
              widget.action!,
            ],
          ],
        ),
        const SizedBox(height: 4),
        IgnorePointer(
          ignoring: widget.disabled,
          child: DropdownButtonHideUnderline(
            child: DropdownButtonFormField2<String>(
              isExpanded: true,
              decoration: InputDecoration(
                hintMaxLines: widget.maxlines,
                floatingLabelBehavior: FloatingLabelBehavior.never,
                labelText: '${AppStrrings.select} ${widget.label}',
                filled: true,
                fillColor: widget.color,
                border: const OutlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.black,
                  ),
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: widget.color != null
                        ? const Color.fromRGBO(223, 223, 223, 1)
                        : Colors.black38,
                  ),
                  borderRadius: const BorderRadius.all(Radius.circular(8)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: widget.color != null
                        ? const Color.fromRGBO(223, 223, 223, 1)
                        : Colors.black,
                  ),
                  borderRadius: const BorderRadius.all(Radius.circular(8)),
                ),
              ),
              validator: widget.validator,
              autovalidateMode:
                  widget.autoValidateMode ?? AutovalidateMode.always,
              items: widget.items.map((final item) {
                return DropdownMenuItem(
                  value: item,
                  //disable default onTap to avoid closing menu when selecting an item
                  enabled: false,
                  child: StatefulBuilder(
                    builder: (final context, final menuSetState) {
                      final isSelected = selectedItems.contains(item);
                      return InkWell(
                        onTap: () {
                          isSelected
                              ? selectedItems.remove(item)
                              : selectedItems.add(item);
                          widget.onChanged?.call(
                            selectedItems.isNotEmpty
                                ? selectedItems.join(',')
                                : null,
                          );
                          setState(() {});
                          menuSetState(() {});
                        },
                        child: Container(
                          height: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Row(
                            children: [
                              if (isSelected)
                                const Icon(Icons.check_box_outlined)
                              else
                                const Icon(Icons.check_box_outline_blank),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  item,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              }).toList(),
              value: selectedItems.isNotEmpty &&
                      widget.items.contains(selectedItems.last)
                  ? selectedItems.last
                  : null,
              dropdownStyleData: const DropdownStyleData(
                maxHeight: 300,
                offset: Offset(0, -10),
              ),
              onChanged: (final value) {},
              selectedItemBuilder: (final context) {
                return widget.items.map(
                  (final item) {
                    return Text(
                      selectedItems.join(', '),
                    );
                  },
                ).toList();
              },
              buttonStyleData: const ButtonStyleData(
                width: 140,
              ),
              dropdownSearchData: widget.isSearchable
                  ? DropdownSearchData(
                      searchController: widget.textController,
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
                          controller: widget.textController,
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
              onMenuStateChange: widget.isSearchable
                  ? (final isOpen) {
                      if (!isOpen) {
                        widget.textController.clear();
                      }
                    }
                  : null,

              menuItemStyleData: MenuItemStyleData(
                height: widget.menuItemHeight,
                padding: EdgeInsets.zero,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
