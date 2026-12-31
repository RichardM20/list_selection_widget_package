import 'package:list_selection_widget/list_selection_widget.dart';

/// A real case: an order form that validates two lists with its other fields.
class CheckoutFormScreen extends StatefulWidget {
  const CheckoutFormScreen({super.key});

  @override
  State<CheckoutFormScreen> createState() => _CheckoutFormScreenState();
}

class _CheckoutFormScreenState extends State<CheckoutFormScreen> {
  static const _shipping = [
    SelectionItem(
      value: 'standard',
      label: 'Standard',
      description: '3 to 5 days',
      trailing: Text('Free'),
    ),
    SelectionItem(
      value: 'express',
      label: 'Express',
      description: 'Tomorrow before noon',
      trailing: Text('9.99'),
    ),
    SelectionItem(
      value: 'pickup',
      label: 'Store pickup',
      description: 'Not available for this order',
      enabled: false,
    ),
  ];

  static const _extras = [
    SelectionItem(value: 'gift', label: 'Gift wrap'),
    SelectionItem(value: 'card', label: 'Greeting card'),
    SelectionItem(value: 'insurance', label: 'Insurance'),
    SelectionItem(value: 'invoice', label: 'Paper invoice'),
  ];

  final _form = GlobalKey<FormState>();
  String _result = '';

  void _submit() {
    final isValid = _form.currentState!.validate();
    setState(() => _result = isValid ? 'Order placed' : '');
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListSelectionTheme(
        data: ListSelectionThemeData.fromColors(
          surface: colors.surface,
          onSurface: colors.onSurface,
          primary: colors.primary,
          outline: colors.outlineVariant,
          error: colors.error,
          mark: SelectionMark.radio,
        ),
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ListSelectionFormField<String>(
                hintText: 'Shipping method',
                listItems: _shipping,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (item) =>
                    item == null ? 'Choose a shipping method' : null,
              ),
              const SizedBox(height: 16),
              MultiListSelectionFormField<String>(
                hintText: 'Extras (up to 2)',
                listItems: _extras,
                maxSelections: 2,
                search: const SelectionSearch(hintText: 'Search extras'),
                iconStyle: const IconStyleData(mark: SelectionMark.checkbox),
                headerBuilder: _buildChips,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _submit,
                child: const Text('Place order'),
              ),
              const SizedBox(height: 16),
              Text(_result, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChips(BuildContext context, SelectionHeaderState<String> state) {
    if (state.selectedItems.isEmpty) return const Text('Extras (up to 2)');
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final item in state.selectedItems)
          Chip(
            label: Text(item.label),
            visualDensity: VisualDensity.compact,
          ),
      ],
    );
  }
}
