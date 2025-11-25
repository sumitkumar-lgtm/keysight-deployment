import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:flutter/material.dart';

class OverlayMultiSelectDropdown extends StatefulWidget {
  const OverlayMultiSelectDropdown({
    super.key,
    required this.title,
    required this.items,
    required this.selectedItems,
    this.onChanged,
    this.disabled = false,
    this.validator,
  });

  final String title;
  final List<String> items;
  final List<String> selectedItems;
  final ValueChanged<List<String>>? onChanged;
  final bool disabled;
  final String? Function(String?)? validator;

  @override
  State<OverlayMultiSelectDropdown> createState() =>
      _OverlayMultiSelectDropdownState();
}

class _OverlayMultiSelectDropdownState extends State<OverlayMultiSelectDropdown>
    with WidgetsBindingObserver {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  final FocusNode _focusNode = FocusNode();
  final TextEditingController _controller = TextEditingController();
  late List<String> _selectedItems;
  bool _overlayTapped = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _focusNode.addListener(_handleFocusChange);
    _selectedItems = List.from(widget.selectedItems);
    _updateText();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    _removeOverlay();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(final AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _removeOverlay();
    }
  }

  void _handleFocusChange() {
    if (_focusNode.hasFocus) {
      _showOverlay();
    } else {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (!_overlayTapped) _removeOverlay();
        _overlayTapped = false;
      });
    }
  }

  void _updateText() {
    _controller.text = _selectedItems.join(', ');
  }

  void _showOverlay() {
    _removeOverlay();
    WidgetsBinding.instance.addPostFrameCallback((final _) {
      final overlay = Overlay.of(context);
      if (mounted) {
        _overlayEntry = _createOverlayEntry();
        overlay.insert(_overlayEntry!);
      }
    });
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  OverlayEntry _createOverlayEntry() {
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox) {
      // The render box is not available yet — exit early or handle gracefully
      return OverlayEntry(builder: (final _) => const SizedBox.shrink());
    }

    final size = renderObject.size;
    final offset = renderObject.localToGlobal(Offset.zero);
    final screenHeight = MediaQuery.of(context).size.height;

    const double overlayHeight = 200;
    final double spaceBelow = screenHeight - offset.dy - size.height;
    final double spaceAbove = offset.dy;

    final bool showAbove =
        spaceBelow < overlayHeight && spaceAbove > overlayHeight;

    return OverlayEntry(
      builder: (final context) {
        return Stack(
          children: [
            Positioned(
              left: offset.dx,
              width: size.width,
              top: showAbove
                  ? offset.dy - overlayHeight + 4 // show above
                  : offset.dy + size.height + 4, // show below
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(8),
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTapDown: (final _) => _overlayTapped = true,
                  child: widget.items.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: Text(AppStrrings.noSuggestions),
                        )
                      : ConstrainedBox(
                          constraints:
                              const BoxConstraints(maxHeight: overlayHeight),
                          child: ListView.builder(
                            padding: const EdgeInsets.all(8),
                            itemCount: widget.items.length,
                            itemBuilder: (final context, final index) {
                              final item = widget.items[index];
                              final isSelected = _selectedItems.contains(item);
                              return CheckboxListTile(
                                title: Text(item),
                                value: isSelected,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                onChanged: (final checked) {
                                  setState(() {
                                    if (checked == true) {
                                      _selectedItems.add(item);
                                    } else {
                                      _selectedItems.remove(item);
                                    }
                                    _updateText();
                                    widget.onChanged?.call(_selectedItems);
                                  });
                                },
                              );
                            },
                          ),
                        ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(final BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Focus(
            focusNode: _focusNode,
            child: IgnorePointer(
              ignoring: widget.disabled,
              child: TextFormField(
                controller: _controller,
                readOnly: true,
                cursorColor: Colors.black,
                decoration: InputDecoration(
                  hintText: "${AppStrrings.select} ${widget.title}",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  focusedBorder: OutlineInputBorder(
                    borderSide:
                        const BorderSide(color: Colors.black54, width: 2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  fillColor: const Color(0xFFF5F5F5),
                  filled: widget.disabled,
                  suffixIcon: const Icon(Icons.arrow_drop_down),
                ),
                validator: widget.validator,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
