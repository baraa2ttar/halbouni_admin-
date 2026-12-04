import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_text_styles.dart';
import '../../../../core/services/setup_service_locator.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/admin_shell.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/error_view.dart';
import '../manager/settings_cubit/settings_cubit.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SettingsCubit>()..load(),
      child: const _SettingsViewBody(),
    );
  }
}

class _SettingsViewBody extends StatelessWidget {
  const _SettingsViewBody();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();

    return AdminPageContent(
      child: BlocConsumer<SettingsCubit, SettingsState>(
        listenWhen: (previous, current) =>
            current is SettingsLoaded && current.feedbackMessage != null,
        listener: (context, state) {
          if (state is! SettingsLoaded) return;
          final message = state.feedbackMessage;
          if (message == null) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor:
                  state.feedbackIsError ? AppColors.error : AppColors.success,
            ),
          );
        },
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Store settings', style: AppTextStyles.heading3),
              const SizedBox(height: 6),
              Text(
                'Manage the delivery fee applied to every new order.',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                constraints: const BoxConstraints(maxWidth: 520),
                child: switch (state) {
                  SettingsFailure() => ErrorView(
                      message: state.message,
                      onRetry: cubit.load,
                    ),
                  SettingsLoaded() => _DeliveryFeeCard(
                      fee: state.fee,
                      isSaving: state.isSaving,
                      validationError: state.validationError,
                      onSave: cubit.save,
                    ),
                  _ => const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DeliveryFeeCard extends StatefulWidget {
  final int fee;
  final bool isSaving;
  final String? validationError;
  final Future<void> Function(String raw) onSave;

  const _DeliveryFeeCard({
    required this.fee,
    required this.isSaving,
    required this.validationError,
    required this.onSave,
  });

  @override
  State<_DeliveryFeeCard> createState() => _DeliveryFeeCardState();
}

class _DeliveryFeeCardState extends State<_DeliveryFeeCard> {
  final _formKey = GlobalKey<FormState>();
  final _focusNode = FocusNode();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.fee.toString());
  }

  @override
  void didUpdateWidget(covariant _DeliveryFeeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fee != widget.fee && !_focusNode.hasFocus) {
      _controller.text = widget.fee.toString();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String? _validate(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.isEmpty) return 'Delivery fee is required';
    final fee = int.tryParse(value);
    if (fee == null) return 'Enter a whole number';
    if (fee < 0) return 'Delivery fee cannot be negative';
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await widget.onSave(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.local_shipping_outlined,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Text('Delivery fee', style: AppTextStyles.heading3),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Current fee: ${formatSyp(widget.fee)}',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _controller,
              focusNode: _focusNode,
              enabled: !widget.isSaving,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: _validate,
              decoration: InputDecoration(
                labelText: 'New delivery fee (SYP)',
                helperText: 'Whole numbers only, 0 or more',
                errorText: widget.validationError,
              ),
              onFieldSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 20),
            CustomButton(
              label: 'Save delivery fee',
              icon: Icons.save_outlined,
              isLoading: widget.isSaving,
              onPressed: widget.isSaving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
