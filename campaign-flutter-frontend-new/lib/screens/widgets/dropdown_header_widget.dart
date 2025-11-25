import 'package:flutter/material.dart';

class DropdownHeader extends StatefulWidget {
  const DropdownHeader({
    super.key,
    this.title,
    this.titleWidget,
    this.isExpanded,
    this.borderRadius,
    this.onTap,
    this.rightWidget,
    this.padding = const EdgeInsets.all(18),
    this.backgroundColor,
    this.borderColor,
    this.child,
  });

  final String? title;
  final Widget? titleWidget;
  final bool? isExpanded;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final BorderRadiusGeometry? borderRadius;
  final Widget? rightWidget;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;
  final Widget? child;

  @override
  State<DropdownHeader> createState() => _DropdownHeaderState();
}

class _DropdownHeaderState extends State<DropdownHeader>
    with SingleTickerProviderStateMixin {
  late ValueNotifier<bool> isExpandedNotifier = ValueNotifier(true);
  late ValueNotifier<bool> isExpandedChildNotifier = ValueNotifier(true);

  @override
  void initState() {
    super.initState();
    isExpandedNotifier = ValueNotifier(widget.isExpanded ?? false);
    isExpandedChildNotifier = ValueNotifier(widget.isExpanded ?? false);
  }

  @override
  Widget build(final BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        borderRadius: widget.borderRadius,
      ),
      padding: widget.padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header section
          InkWell(
            onTap: () {
              isExpandedChildNotifier.value = !isExpandedChildNotifier.value;

              Future.delayed(const Duration(milliseconds: 500), () {
                isExpandedNotifier.value = !isExpandedNotifier.value;
                if (widget.onTap != null) {
                  // ignore: prefer_null_aware_method_calls
                  widget.onTap!();
                }
              });
            },
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: const Color(0xffE8E8E8),
                border: widget.borderColor != null
                    ? Border.all(
                        color: widget.borderColor!,
                        width: 1.0,
                      )
                    : Border(
                        bottom: BorderSide(
                          color: Colors.grey.shade300,
                          width: 1.0,
                        ),
                      ),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 10),
                  Padding(
                    padding: const EdgeInsets.all(5),
                    child: ValueListenableBuilder<bool>(
                      valueListenable: isExpandedNotifier,
                      builder: (final context, final isExpandedValue, final child) {
                        return AnimatedRotation(
                          duration: const Duration(milliseconds: 200),
                          turns: isExpandedValue ? 0.5 : 0.0, // 180° rotation
                          child: const Icon(
                            Icons.expand_more,
                            size: 25,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: widget.titleWidget != null
                        ? widget.titleWidget!
                        : widget.title == null
                            ? const SizedBox()
                            : Text(
                                widget.title!,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xff282828),
                                ),
                              ),
                  ),
                  if (widget.rightWidget != null) widget.rightWidget!,
                ],
              ),
            ),
          ),

          // Animated expanded content
          ValueListenableBuilder<bool>(
            valueListenable: isExpandedNotifier,
            builder: (final context, final isExpandedValue, final child) {
              return AnimatedSize(
                duration: const Duration(milliseconds: 400),
                curve: Curves.linear,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: isExpandedValue ? double.infinity : 0,
                  ),
                  child: ValueListenableBuilder<bool>(
                    valueListenable: isExpandedChildNotifier,
                    builder: (final context, final isExpandedChildData, final _) {
                      return isExpandedChildData
                          ? widget.child!
                          : const SizedBox();
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class DropdownHeader2 extends StatelessWidget {
  const DropdownHeader2({
    super.key,
    this.title,
    this.titleWidget,
    required this.isExpanded,
    this.onTap,
    this.rightWidget,
    this.padding = const EdgeInsets.all(18),
    this.backgroundColor,
    this.backgroundBorderRadius,
    this.borderColor,
    this.child,
  });

  final String? title;
  final Widget? titleWidget;
  final bool isExpanded;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final double? backgroundBorderRadius;
  final Widget? rightWidget;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;
  final Widget? child;

  @override
  Widget build(final BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(backgroundBorderRadius ?? 0),
      ),
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: const Color(0xffE8E8E8),
                border: borderColor != null
                    ? Border.all(
                        color: borderColor!,
                        width: 1.0,
                      )
                    : Border(
                        bottom: BorderSide(
                          color: Colors.grey.shade300,
                          width: 1.0,
                        ),
                      ),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 10),
                  Padding(
                    padding: const EdgeInsets.all(5),
                    child: AnimatedRotation(
                      duration: const Duration(milliseconds: 200),
                      turns: isExpanded ? 0.5 : 0.0,
                      child: const Icon(Icons.expand_more, size: 25),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: titleWidget != null
                        ? titleWidget!
                        : Text(
                            title!,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xff282828),
                            ),
                          ),
                  ),
                  if (rightWidget != null) rightWidget!,
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 400),
            curve: Curves.linear,
            child: isExpanded ? child ?? const SizedBox() : const SizedBox(),
          ),
        ],
      ),
    );
  }
}
