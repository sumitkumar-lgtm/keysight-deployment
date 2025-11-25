import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PrimaryTextField extends StatefulWidget {
  const PrimaryTextField({
    super.key,
    this.isTooltipRequired = true,
    this.initialValue,
    this.label,
    this.action,
    required this.hintText,
    this.description,
    this.disabled = false,
    this.readOnly = false,
    this.maxLines,
    this.inputFormatters,
    this.controller,
    this.onTap,
    this.onChanged,
    this.validator,
    this.isCustomStyle = false,
  });

  final bool isTooltipRequired;
  final String? hintText;
  final String? description;
  final Widget? label;
  final Widget? action;
  final String? initialValue;
  final bool disabled;
  final bool readOnly;
  final int? maxLines;
  final List<TextInputFormatter>? inputFormatters;
  final TextEditingController? controller;
  final VoidCallback? onTap;
  final ValueChanged<String?>? onChanged;
  final String? Function(String?)? validator;
  final bool isCustomStyle;

  @override
  State<PrimaryTextField> createState() => _PrimaryTextFieldState();
}

class _PrimaryTextFieldState extends State<PrimaryTextField> {
  TextEditingController textEditingController = TextEditingController();

  @override
  void initState() {
    if (widget.controller == null && widget.initialValue == null) {
      textEditingController.clear();
    } else if (widget.initialValue == null && widget.controller != null) {
      textEditingController = widget.controller!;
    } else if (widget.initialValue != null) {
      textEditingController.text = widget.initialValue!;
    }

    super.initState();
  }

  @override
  Widget build(final BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((final _) {
      if (widget.controller == null && widget.initialValue == null) {
        textEditingController.clear();
      } else if (widget.initialValue == null && widget.controller != null) {
        textEditingController = widget.controller!;
      } else if (widget.initialValue != null) {
        textEditingController.text = widget.initialValue ?? '';
      }
    });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) widget.label!,
        if (widget.label == null && widget.hintText != null)
          Row(
            children: [
              Text(
                widget.hintText!,
                style: const TextStyle(
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 2),
              if (widget.isTooltipRequired)
                Tooltip(
                  message: widget.description ??
                      '${AppStrrings.thisIsAnAnnotationTooltipFor} ${widget.hintText?.replaceAll('*', '')}',
                  child: const Icon(
                    Icons.info_outline,
                    color: Colors.black,
                    size: 16,
                  ),
                ),
              if (widget.action != null) ...[
                const Spacer(),
                widget.action!,
              ],
            ],
          ),
        const SizedBox(height: 4),
        IgnorePointer(
          ignoring: widget.disabled,
          child: TextFormField(
            readOnly: widget.readOnly,
            controller: textEditingController,
            maxLines: widget.maxLines,
            decoration: InputDecoration(
              hintText: widget.hintText?.replaceAll('*', ''),
              fillColor: Colors.white,
              filled: widget.isCustomStyle ? true : widget.disabled,
              focusColor: widget.isCustomStyle ? Colors.white : null,
              hoverColor: widget.isCustomStyle ? Colors.white : null,
              border: OutlineInputBorder(
                borderSide: const BorderSide(
                  color: Color.fromRGBO(223, 223, 223, 1),
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              focusedBorder: widget.isCustomStyle
                  ? OutlineInputBorder(
                      borderSide: const BorderSide(
                        color: Color.fromRGBO(223, 223, 223, 1),
                      ),
                      borderRadius: BorderRadius.circular(8),
                    )
                  : null,
              enabledBorder: widget.isCustomStyle
                  ? OutlineInputBorder(
                      borderSide: const BorderSide(
                        color: Color.fromRGBO(223, 223, 223, 1),
                      ),
                      borderRadius: BorderRadius.circular(8),
                    )
                  : null,
            ),
            inputFormatters: widget.inputFormatters,
            validator: widget.validator,
            onTap: widget.onTap,
            onChanged: widget.onChanged,
          ),
        ),
      ],
    );
  }
}

class PrimaryTextField2 extends StatefulWidget {
  const PrimaryTextField2({
    super.key,
    this.isTooltipRequired = true,
    this.initialValue,
    this.label,
    this.action,
    required this.hintText,
    this.description,
    this.disabled = false,
    this.readOnly = false,
    this.maxLines,
    this.inputFormatters,
    this.onTap,
    this.onChanged,
    this.validator,
  });

  final bool isTooltipRequired;
  final String? hintText;
  final String? description;
  final Widget? label;
  final Widget? action;
  final String? initialValue;
  final bool disabled;
  final bool readOnly;
  final int? maxLines;
  final List<TextInputFormatter>? inputFormatters;
  final VoidCallback? onTap;
  final ValueChanged<String?>? onChanged;
  final String? Function(String?)? validator;

  @override
  State<PrimaryTextField2> createState() => _PrimaryTextField2State();
}

class _PrimaryTextField2State extends State<PrimaryTextField2> {
  String textEditingControllerValue = "";
  TextEditingController textEditingController = TextEditingController();
  bool onTyping = false;

  @override
  void initState() {
    if (widget.initialValue != null && onTyping == false) {
      textEditingController.text = widget.initialValue ?? '';
    }
    super.initState();
  }

  @override
  void didChangeDependencies() {
    if (widget.initialValue != null && onTyping == false) {
      textEditingController.text = widget.initialValue ?? "";
    }

    super.didChangeDependencies();
  }

  @override
  Widget build(final BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((final _) {
      if (widget.initialValue != null && onTyping == false) {
        textEditingController.text = widget.initialValue ?? '';
      }
    });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) widget.label!,
        if (widget.label == null && widget.hintText != null)
          Row(
            children: [
              Text(
                widget.hintText!,
                style: const TextStyle(
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 2),
              if (widget.isTooltipRequired)
                Tooltip(
                  message: widget.description ??
                      '${AppStrrings.thisIsAnAnnotationTooltipFor} ${widget.hintText?.replaceAll('*', '')}',
                  child: const Icon(
                    Icons.info_outline,
                    color: Colors.black,
                    size: 16,
                  ),
                ),
              if (widget.action != null) ...[
                const Spacer(),
                widget.action!,
              ],
            ],
          ),
        const SizedBox(height: 4),
        IgnorePointer(
          ignoring: widget.disabled,
          child: TextFormField(
            controller: textEditingController,
            readOnly: widget.readOnly,
            maxLines: widget.maxLines,
            decoration: InputDecoration(
              hintText: widget.hintText?.replaceAll('*', ''),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              fillColor: const Color(0xFFF5F5F5),
              filled: widget.disabled,
            ),
            inputFormatters: widget.inputFormatters,
            validator: widget.validator,
            onTap: widget.onTap,
            onChanged: (final v) {
              onTyping = true;
              if (widget.onChanged != null) {
                // ignore: prefer_null_aware_method_calls
                widget.onChanged!(v);
              }
            },
          ),
        ),
      ],
    );
  }
}

class PrimaryTextField3 extends StatefulWidget {
  const PrimaryTextField3({
    super.key,
    this.isTooltipRequired = true,
    this.initialValue,
    this.label,
    this.action,
    required this.hintText,
    this.description,
    this.disabled = false,
    this.readOnly = false,
    this.maxLines,
    this.inputFormatters,
    this.controller,
    this.onTap,
    this.onChanged,
    this.validator,
  });

  final bool isTooltipRequired;
  final String? hintText;
  final String? description;
  final Widget? label;
  final Widget? action;
  final String? initialValue;
  final bool disabled;
  final bool readOnly;
  final int? maxLines;
  final List<TextInputFormatter>? inputFormatters;
  final TextEditingController? controller;
  final VoidCallback? onTap;
  final ValueChanged<String?>? onChanged;
  final String? Function(String?)? validator;

  @override
  State<PrimaryTextField3> createState() => _PrimaryTextField3State();
}

class _PrimaryTextField3State extends State<PrimaryTextField3> {
  late final TextEditingController _controller;
  late final bool _isExternalController;

  @override
  void initState() {
    super.initState();

    if (widget.controller != null) {
      _controller = widget.controller!;
      _isExternalController = true;
    } else {
      _controller = TextEditingController(text: widget.initialValue ?? "");
      _isExternalController = false;
    }
  }

  @override
  void didUpdateWidget(covariant final PrimaryTextField3 oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Only update our internal controller
    if (!_isExternalController) {
      final newValue = widget.initialValue ?? "";
      if (newValue != _controller.text) {
        WidgetsBinding.instance.addPostFrameCallback((final _) {
          _controller.text = newValue;
        });
      }
    }
  }

  @override
  void dispose() {
    if (!_isExternalController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) widget.label!,
        if (widget.label == null && widget.hintText != null)
          Row(
            children: [
              Text(
                widget.hintText!,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(width: 2),
              if (widget.isTooltipRequired)
                Tooltip(
                  message: widget.description ??
                      '${AppStrrings.thisIsAnAnnotationTooltipFor} ${widget.hintText?.replaceAll('*', '')}',
                  child: const Icon(
                    Icons.info_outline,
                    color: Colors.black,
                    size: 16,
                  ),
                ),
              if (widget.action != null) ...[
                const Spacer(),
                widget.action!,
              ],
            ],
          ),
        const SizedBox(height: 4),
        IgnorePointer(
          ignoring: widget.disabled,
          child: TextFormField(
            controller: _controller, // ✅ always controller, never initialValue
            readOnly: widget.readOnly,
            maxLines: widget.maxLines,
            decoration: InputDecoration(
              hintText: widget.hintText?.replaceAll('*', ''),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              fillColor: const Color(0xFFF5F5F5),
              filled: widget.disabled,
            ),
            inputFormatters: widget.inputFormatters,
            validator: widget.validator,
            onTap: widget.onTap,
            onChanged: widget.onChanged,
          ),
        ),
      ],
    );
  }
}
