import 'dart:async';

import 'package:flutter/material.dart';

/// A search field that debounces [onChanged] so a request is issued once the
/// user stops typing instead of on every keystroke.
///
/// [onSubmitted] (if provided) still fires immediately, so pressing enter
/// skips the debounce for users who already know what they want.
class SearchBarWidget extends StatefulWidget {
  final String hint;
  final String? initialValue;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;
  final Duration debounce;

  const SearchBarWidget({
    super.key,
    this.hint = 'Search...',
    this.initialValue,
    required this.onChanged,
    this.onClear,
    this.debounce = const Duration(milliseconds: 400),
  });

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  late final TextEditingController _controller;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue ?? '');
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    // The clear button is only meaningful once there is something to clear.
    setState(() {});

    _debounceTimer?.cancel();
    _debounceTimer = Timer(widget.debounce, () => widget.onChanged(value));
  }

  void _clear() {
    _debounceTimer?.cancel();
    _controller.clear();
    setState(() {});
    (widget.onClear ?? () => widget.onChanged(''))();
  }

  void _submit(String value) {
    _debounceTimer?.cancel();
    widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.clear),
                tooltip: 'Clear search',
                onPressed: _clear,
              ),
      ),
      onChanged: _onChanged,
      onSubmitted: _submit,
    );
  }
}
