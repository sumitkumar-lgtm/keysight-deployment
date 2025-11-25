import 'package:flutter/material.dart';

class CustomTacticsContainer extends StatefulWidget {
  const CustomTacticsContainer({
    super.key,
    required this.tactic,
    this.selectedItems = const [],
    this.onChanged,
  });

  final List tactic;
  final List<String> selectedItems;
  final ValueChanged<List<String>?>? onChanged;

  @override
  State<CustomTacticsContainer> createState() => _CustomTacticsContainerState();
}

class _CustomTacticsContainerState extends State<CustomTacticsContainer> {
  List<String> selectedTactics = [];
  List<String> tactics = [];
  @override
  void initState() {
    selectedTactics = List.from(widget.selectedItems);
    super.initState();
  }

  @override
  void didUpdateWidget(covariant final CustomTacticsContainer oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Check if the selected items changed
    if (widget.selectedItems != oldWidget.selectedItems) {
      selectedTactics = List.from(widget.selectedItems);
      setState(() {}); // Trigger rebuild to reflect checkbox state
    }
  }

  @override
  Widget build(final BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color.fromRGBO(223, 223, 223, 1)),
        borderRadius: BorderRadius.circular(8),
      ),
      constraints: const BoxConstraints(minHeight: 200, maxHeight: 200),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: widget.tactic.length,
        itemBuilder: (final context, final index) {
          final bool isSelected =
              selectedTactics.contains(widget.tactic[index]);
          return InkWell(
            onTap: () {
              isSelected
                  ? selectedTactics.remove(widget.tactic[index])
                  : selectedTactics.add(widget.tactic[index]);
              widget.onChanged?.call(
                selectedTactics.isNotEmpty ? selectedTactics : null,
              );
              setState(() {});
            },
            child: Row(
              children: [
                if (isSelected)
                  const Icon(Icons.check_box_outlined)
                else
                  const Icon(Icons.check_box_outline_blank),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    widget.tactic[index],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
