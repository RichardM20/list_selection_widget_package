import 'package:list_selection_widget/list_selection_widget.dart';

/// 10,000 options with search, select all and a controller.
class LargeListScreen extends StatefulWidget {
  const LargeListScreen({super.key});

  @override
  State<LargeListScreen> createState() => _LargeListScreenState();
}

class _LargeListScreenState extends State<LargeListScreen> {
  static final _products = [
    for (var i = 1; i <= 10000; i++)
      SelectionItem(value: i, label: 'Product $i'),
  ];

  final _controller = ListSelectionController<int>();
  List<SelectionItem<int>> _selected = [];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('10,000 options')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton(
                onPressed: _controller.toggle,
                child: const Text('Open or close'),
              ),
              OutlinedButton(
                onPressed: _controller.clear,
                child: const Text('Clear'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ListSelectionWidget<int>.multi(
            hintText: 'Choose products',
            listItems: _products,
            multiSelectValues: _selected,
            onMultiItemsSelected: (items) => setState(() => _selected = items),
            selectedTitleBuilder: (items) =>
                items.isEmpty ? 'Choose products' : '${items.length} selected',
            controller: _controller,
            lazyRows: true,
            search: const SelectionSearch(),
            selectAll: const SelectAllOption(),
            keyboardNavigation: true,
            iconStyle: const IconStyleData(mark: SelectionMark.checkbox),
          ),
        ],
      ),
    );
  }
}
