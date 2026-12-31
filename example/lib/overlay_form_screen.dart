import 'package:list_selection_widget/list_selection_widget.dart';

/// A form where the list opens over the inputs below, or pushes them down.
class OverlayFormScreen extends StatefulWidget {
  const OverlayFormScreen({super.key});

  @override
  State<OverlayFormScreen> createState() => _OverlayFormScreenState();
}

class _OverlayFormScreenState extends State<OverlayFormScreen> {
  static const _countries = [
    SelectionItem(value: 'ar', label: 'Argentina'),
    SelectionItem(value: 'br', label: 'Brazil'),
    SelectionItem(value: 'cl', label: 'Chile'),
    SelectionItem(value: 'co', label: 'Colombia'),
    SelectionItem(value: 'mx', label: 'Mexico'),
    SelectionItem(value: 'pe', label: 'Peru'),
    SelectionItem(value: 'uy', label: 'Uruguay'),
  ];

  ListOpenMode _openMode = ListOpenMode.overlay;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Delivery address')),
      body: ListSelectionTheme(
        data: ListSelectionThemeData.fromColors(
          surface: colors.surface,
          onSurface: colors.onSurface,
          primary: colors.primary,
          outline: colors.outline,
          error: colors.error,
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<ListOpenMode>(
              segments: const [
                ButtonSegment(
                  value: ListOpenMode.overlay,
                  label: Text('Over the page'),
                ),
                ButtonSegment(
                  value: ListOpenMode.inline,
                  label: Text('Inside the page'),
                ),
              ],
              selected: {_openMode},
              onSelectionChanged: (modes) =>
                  setState(() => _openMode = modes.single),
            ),
            const SizedBox(height: 16),
            ListSelectionFormField<String>(
              hintText: 'Country',
              listItems: _countries,
              openMode: _openMode,
              search: const SelectionSearch(hintText: 'Search a country'),
              paddingData: const PaddingData(
                contentPadding: EdgeInsets.all(12),
              ),
              maxHeight: 150,
            ),
            for (final label in ['City', 'Street', 'Postal code'])
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: TextField(
                  decoration: InputDecoration(
                    labelText: label,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
