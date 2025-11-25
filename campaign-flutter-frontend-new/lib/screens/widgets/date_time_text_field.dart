import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateTimeTextField extends StatefulWidget {
  const DateTimeTextField({
    super.key,
    required this.label,
    this.controller,
    required this.type,
    this.onChnage,
    this.disabled = false,
    this.initialDate,
    this.firstDate,
    this.initialTime = const TimeOfDay(hour: 0, minute: 0),
    this.validator,
    this.description,
  });

  final String label;
  final TextEditingController? controller;
  final DateTimeType type;
  final bool disabled;
  final DateTime? initialDate;
  final DateTime? firstDate;
  final TimeOfDay? initialTime;
  final Function(String)? onChnage;
  final String? Function(String?)? validator;
  final String? description;

  @override
  State<DateTimeTextField> createState() => _DateTimeTextFieldState();
}

class _DateTimeTextFieldState extends State<DateTimeTextField> {
  final TextEditingController _controller = TextEditingController();
  DateTime? initialDate;
  TimeOfDay? initialTime;

  Future<void> _selectDate(
    final BuildContext context,
    final TextEditingController controller,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: (controller.text.isNotEmpty)
          ? DateTime.parse(controller.text)
          : widget.firstDate,
      firstDate: widget.firstDate != null ? widget.firstDate! : DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      controller.text = DateFormat('yyyy-MM-dd').format(picked);
      if (widget.onChnage != null) {
        widget.onChnage!(controller.text).call();
      }
    }
  }

  Future<void> _selectTime(
    final BuildContext context,
    final TextEditingController controller,
  ) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      // setState(() {});
      controller.text = formatTimeTo24Hour(picked);
    }
  }

  String formatTimeTo24Hour(final TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    final format = DateFormat.Hm(); // 24-hour format (e.g., "14:30")
    return format.format(dt);
  }

  @override
  Widget build(final BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((final _) {
      if (widget.initialDate == null) {
        _controller.text = "";
      }
      if (widget.initialDate != null) {
        initialDate = widget.initialDate!;
        _controller.text = DateFormat('yyyy-MM-dd').format(initialDate!);
      }
      if (initialTime != null) {
        initialTime = widget.initialTime ?? const TimeOfDay(hour: 0, minute: 0);
      }
    });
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
            Tooltip(
              message: widget.description ??
                  '${AppStrrings.thisIsAnAnnotationTooltipFor} ${widget.label.replaceAll('*', '')}',
              child: const Icon(
                Icons.info_outline,
                color: Colors.black,
                size: 16,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        IgnorePointer(
          ignoring: widget.disabled,
          child: TextFormField(
            validator: (final v) {
              if (widget.validator != null) {
                return widget.validator!(v);
              } else {
                return null;
              }
            },
            controller: _controller,
            readOnly: true,
            onTap: () => widget.type == DateTimeType.date
                ? _selectDate(context, _controller)
                : _selectTime(context, _controller),
            decoration: InputDecoration(
              hintText: widget.type == DateTimeType.date
                  ? 'Select Date'
                  : 'Select Time',
              suffixIcon: const Icon(Icons.calendar_month),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              // fillColor: Color(0xFFF5F5F5),
              // filled: widget.disabled,
            ),
          ),
        ),
      ],
    );
  }
}

enum DateTimeType {
  date,
  time,
}
