import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/item.dart';
import '../../shared/widgets/choice_chip_row.dart';
import '../../shared/widgets/content_width.dart';
import '../../services/auth_service.dart';
import '../../services/items_service.dart';

class PostItemScreen extends StatefulWidget {
  const PostItemScreen({super.key});
  @override
  State<PostItemScreen> createState() => _PostItemScreenState();
}

class _PostItemScreenState extends State<PostItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _course = TextEditingController(text: authService.course);
  final _value = TextEditingController();
  final _swapFor = TextEditingController();
  String _category = categories.first;
  String _year = years.first;
  int _condition = 2;
  int _type = 0;

  static const _types = [ListingType.sell, ListingType.swap, ListingType.free];

  bool get _selling => _types[_type] == ListingType.sell;
  bool get _swapping => _types[_type] == ListingType.swap;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _course.dispose();
    _value.dispose();
    _swapFor.dispose();
    super.dispose();
  }

  String? _required(String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final value = double.tryParse(_value.text.trim()) ?? 0;
    itemsService.addItem(Item(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _title.text.trim(),
      description: _description.text.trim(),
      category: _category,
      course: _course.text.trim().toUpperCase(),
      year: _year,
      condition: conditions[_condition],
      ownerName: authService.name,
      ownerInfo: '${authService.course} ${authService.year}, ${authService.campus}',
      type: _types[_type],
      price: _selling ? value : 0,
      worth: value,
      swapFor: _swapping && _swapFor.text.trim().isNotEmpty ? _swapFor.text.trim() : null,
      mine: true,
    ));
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Posted. Find it under Profile, Active.')));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Post an item')),
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 640,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _PhotoPlaceholder(),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _title,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Title'),
                    validator: _required,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _description,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: _category,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: [for (final c in categories) DropdownMenuItem(value: c, child: Text(c))],
                    onChanged: (v) => setState(() => _category = v ?? _category),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _course,
                    decoration: const InputDecoration(labelText: 'Course this item is useful for'),
                    validator: _required,
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: _year,
                    decoration: const InputDecoration(labelText: 'Year level'),
                    items: [for (final y in years) DropdownMenuItem(value: y, child: Text(y))],
                    onChanged: (v) => setState(() => _year = v ?? _year),
                  ),
                  const SizedBox(height: 20),
                  Semantics(header: true, child: Text('Condition', style: text.titleMedium)),
                  const SizedBox(height: 8),
                  ChoiceChipRow(labels: conditions, selected: _condition, onSelected: (i) => setState(() => _condition = i)),
                  const SizedBox(height: 20),
                  Semantics(header: true, child: Text('How do you want to pass it on?', style: text.titleMedium)),
                  const SizedBox(height: 8),
                  ChoiceChipRow(
                    labels: const ['Sell', 'Swap', 'Give away'],
                    selected: _type,
                    onSelected: (i) => setState(() => _type = i),
                  ),
                  if (_swapping) ...[
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _swapFor,
                      maxLength: 200,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Looking for in return',
                        hintText: 'e.g. Lab gown size L, or a calculator',
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _value,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: _selling ? 'Price (\u20B1)' : 'Estimated value (\u20B1, optional)',
                      helperText: _selling ? null : 'Only used for your own profile counter',
                    ),
                    validator: (v) => (_selling && double.tryParse(v ?? '') == null) ? 'Enter a price' : null,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(onPressed: _submit, child: const Text('Post item')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Photo upload is not implemented yet; this slot is for that
class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Add photo. Not available in this prototype yet.',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Photo upload is not implemented yet.')),
        ),
        child: Container(
          height: 110,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.teal.withValues(alpha: 0.5), width: 1.5),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_a_photo_outlined, color: AppColors.teal),
              SizedBox(height: 4),
              Text('Photos (coming with the backend)', style: TextStyle(fontSize: 12, color: AppColors.inkMuted)),
            ],
          ),
        ),
      ),
    );
  }
}