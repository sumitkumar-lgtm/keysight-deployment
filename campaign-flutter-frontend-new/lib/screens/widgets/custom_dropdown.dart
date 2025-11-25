// ignore_for_file: prefer_null_aware_method_calls

import 'package:campaign_flutter_frontend/core/extensions/extensions.dart';
import 'package:flutter/material.dart';

class CustomDropdown extends StatefulWidget {
  const CustomDropdown({
    super.key,
    required this.items,
    required this.hintText,
    this.margin,
    this.padding,
    this.decoration,
    this.value,
    this.onChanged,
    this.onTapCross,
    this.isShowCrossButton = false,
  });

  final List<String> items;
  final String hintText;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final BoxDecoration? decoration;
  final String? value;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTapCross;
  final bool isShowCrossButton;

  @override
  State<CustomDropdown> createState() => _CustomDropdownState();
}

class _CustomDropdownState extends State<CustomDropdown> {
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  late String? selectedValue;

  @override
  void initState() {
    super.initState();
    selectedValue = widget.value;
  }

  @override
  void didUpdateWidget(covariant final  CustomDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      selectedValue = widget.value;
    }
  }

  void _toggleDropdown() {
    if (_overlayEntry != null) {
      _removeDropdown();
    } else {
      _showDropdown();
    }
  }

  void _showDropdown() {
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox) return;

    final size = renderObject.size;

    _overlayEntry = OverlayEntry(
      builder: (final context) => Stack(
        children: [
          // Dismiss area
          Positioned.fill(
            child: GestureDetector(
              onTap: _removeDropdown,
              child: Container(color: Colors.transparent),
            ),
          ),
          // Dropdown Menu
          Positioned(
            width: size.width,
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: Offset(0, size.height + 8),
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(6),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.3,
                  ),
                  child: ListView(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    children: widget.items
                        .map(
                          (final item) => ListTile(
                            title: Text(item),
                            onTap: () {
                              setState(() {
                                selectedValue = item;
                              });
                              widget.onChanged?.call(item);
                              _removeDropdown();
                            },
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeDropdown() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  void dispose() {
    _removeDropdown();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: InkWell(
        onTap: _toggleDropdown,
        child: Container(
          width: double.infinity,
          margin: widget.margin,
          padding: widget.padding ?? const EdgeInsets.all(8),
          decoration: widget.decoration,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                selectedValue ?? widget.hintText,
                style: TextStyle(
                  color: selectedValue != null
                      ? Colors.black
                      : Colors.grey.shade600,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Row(
                children: [
                  if (selectedValue != null && widget.isShowCrossButton)
                    InkWell(
                      onTap: () {
                        if (widget.onTapCross != null) {
                          widget.onTapCross!();
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(5.0),
                        color: Colors.transparent,
                        child: const Icon(
                          Icons.close,
                          color: Colors.black,
                          size: 18,
                        ),
                      ),
                    ),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Colors.black,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CustomDropdownFormField extends FormField<String> {
  CustomDropdownFormField({
    super.key,
    required final List<String> items,
    final String? value,
    required final String hintText,
    super.validator,
    final void Function(String?)? onChanged,
  }) : super(
          initialValue: value,
          builder: (final state) => _CustomDropdownFieldContent(
            state: state,
            items: items,
            hintText: hintText,
            onChanged: onChanged,
          ),
        );
}

class _CustomDropdownFieldContent extends StatefulWidget {
  const _CustomDropdownFieldContent({
    required this.state,
    required this.items,
    required this.hintText,
    this.onChanged,
  });

  final FormFieldState<String> state;
  final List<String> items;
  final String hintText;
  final void Function(String?)? onChanged;

  @override
  State<_CustomDropdownFieldContent> createState() =>
      _CustomDropdownFieldContentState();
}

class _CustomDropdownFieldContentState
    extends State<_CustomDropdownFieldContent> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  void _showDropdown() {
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox) return;
    final size = renderObject.size;
    _overlayEntry = OverlayEntry(
      builder: (final context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: _removeDropdown,
              child: Container(color: Colors.transparent),
            ),
          ),
          Positioned(
            width: context.screenWidth,
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: Offset(0, size.height + 8),
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(6),
                child: ListView(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  children: widget.items
                      .map(
                        (final item) => ListTile(
                          title: Text(item),
                          onTap: () {
                            widget.state.didChange(item);
                            if (widget.onChanged != null) {
                              widget.onChanged!(item);
                            }
                            _removeDropdown();
                          },
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeDropdown() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  void dispose() {
    _removeDropdown();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OutlinedButton(
            onPressed: _showDropdown,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.state.value ?? widget.hintText,
                  style: TextStyle(
                    color: widget.state.value != null
                        ? Colors.black
                        : Colors.grey.shade600,
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.black),
              ],
            ),
          ),
          if (widget.state.hasError)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 8),
              child: Text(
                widget.state.errorText ?? '',
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }
}
