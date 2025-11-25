import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:flutter/material.dart';

class PaginationWidget extends StatefulWidget {
  const PaginationWidget({
    super.key,
    required this.initialPage,
    required this.totalPages,
    required this.onPageChanged,
  });

  final int initialPage;
  final int totalPages;
  final Function(int) onPageChanged;

  @override
  State<PaginationWidget> createState() => _PaginationWidgetState();
}

class _PaginationWidgetState extends State<PaginationWidget> {
  late int currentPage;

  @override
  void initState() {
    super.initState();
    currentPage = widget.initialPage;
  }

  void _goToPage(final int page) {
    if (page >= 1 && page <= widget.totalPages) {
      setState(() {
        currentPage = page;
      });
      widget.onPageChanged(currentPage);
    }
  }

  @override
  Widget build(final BuildContext context) {
    return Padding(
      padding: const EdgeInsetsGeometry.only(top: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            iconSize: 10,
            onPressed:
                currentPage > 1 ? () => _goToPage(currentPage - 1) : null,
            icon: const Icon(
              Icons.arrow_back,
              size: 10,
            ),
          ),
          Text(
            '${AppStrrings.page} $currentPage ${AppStrrings.of} ${widget.totalPages}',
            style: const TextStyle(fontSize: 10),
          ),
          IconButton(
            iconSize: 10,
            onPressed: currentPage < widget.totalPages
                ? () => _goToPage(currentPage + 1)
                : null,
            icon: const Icon(
              Icons.arrow_forward,
              size: 10,
            ),
          ),
        ],
      ),
    );
  }
}
