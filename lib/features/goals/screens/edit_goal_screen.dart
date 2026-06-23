import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../providers/goal_provider.dart';

class EditGoalScreen extends ConsumerStatefulWidget {
  final String goalId;

  const EditGoalScreen({super.key, required this.goalId});

  @override
  ConsumerState<EditGoalScreen> createState() => _EditGoalScreenState();
}

class _EditGoalScreenState extends ConsumerState<EditGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _targetAmountController = TextEditingController();
  final _currentAmountController = TextEditingController();
  DateTime? _selectedDate;
  bool _isSubmitting = false;
  bool _initialized = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _targetAmountController.dispose();
    _currentAmountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) return;

    final goalsState = ref.read(goalsProvider);
    final goal =
        goalsState.goals.where((g) => g.id == widget.goalId).firstOrNull;
    if (goal == null) return;

    setState(() => _isSubmitting = true);

    final updated = goal.copyWith(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      targetAmount: double.parse(_targetAmountController.text.trim()),
      currentAmount: double.parse(
        _currentAmountController.text.trim().isEmpty
            ? '0'
            : _currentAmountController.text.trim(),
      ),
      deadline: _selectedDate,
    );

    final success =
        await ref.read(goalsProvider.notifier).updateGoal(updated);

    setState(() => _isSubmitting = false);

    if (success && mounted) {
      context.pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to update goal')),
      );
    }
  }

  String get _formattedDate {
    if (_selectedDate == null) return 'Select date';
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[_selectedDate!.month - 1]} ${_selectedDate!.day}, ${_selectedDate!.year}';
  }

  @override
  Widget build(BuildContext context) {
    final goalsState = ref.watch(goalsProvider);
    final goal =
        goalsState.goals.where((g) => g.id == widget.goalId).firstOrNull;

    if (goal != null && !_initialized) {
      _initialized = true;
      _titleController.text = goal.title;
      _descriptionController.text = goal.description;
      _targetAmountController.text = goal.targetAmount.toStringAsFixed(2);
      _currentAmountController.text = goal.currentAmount.toStringAsFixed(2);
      _selectedDate = goal.deadline;
    }

    final bool isLoading = goal == null;

    if (isLoading && goalsState.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Goal')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Goal')),
        body: Center(
          child: Text(
            'Goal not found',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Goal'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Edit Details',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _titleController,
                  label: 'Goal Title',
                  hint: 'e.g. Emergency Fund',
                  prefixIcon: const Icon(Icons.flag_outlined),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Title is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _descriptionController,
                  label: 'Description',
                  hint: 'Optional description',
                  prefixIcon: const Icon(Icons.description_outlined),
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.newline,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _targetAmountController,
                  label: 'Target Amount',
                  hint: '0.00',
                  prefixIcon: const Icon(Icons.trending_up_rounded),
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Target amount is required';
                    }
                    final amount = double.tryParse(value.trim());
                    if (amount == null || amount <= 0) {
                      return 'Amount must be greater than 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _currentAmountController,
                  label: 'Current Amount',
                  hint: '0.00',
                  prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Deadline',
                      prefixIcon: const Icon(Icons.calendar_today_outlined),
                      suffixIcon: const Icon(Icons.arrow_drop_down),
                    ),
                    child: Text(
                      _formattedDate,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppColors.onSurface,
                          ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: 'Save Changes',
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
