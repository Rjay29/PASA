import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/item.dart';
import '../../shared/widgets/choice_chip_row.dart';
import '../../shared/widgets/content_width.dart';
import '../../services/auth_service.dart';
import '../../services/items_service.dart';
import '../price_insights/price_insights_screen.dart';

class PostItemScreen extends StatefulWidget {
  const PostItemScreen({super.key});
  @override
  State<PostItemScreen> createState() => _PostItemScreenState();
}

class _PostItemScreenState extends State<PostItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _value = TextEditingController();
  final _swapFor = TextEditingController();
  String _category = categories.first;
  String _year = years.first;
  String _course = allCourses;
  int _condition = 2;
  int _type = 0;
  Uint8List? _photo;
  String? _photoName;
  bool _busy = false;

  static const _types = [ListingType.sell, ListingType.swap, ListingType.free];

  bool get _selling => _types[_type] == ListingType.sell;
  bool get _swapping => _types[_type] == ListingType.swap;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _value.dispose();
    _swapFor.dispose();
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  void _say(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _pickPhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take photo'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    try {
      // Shrink on the phone first: uploads are faster and stay well under the 5 MB limit.
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _photo = bytes;
        _photoName = file.name;
      });
    } catch (e) {
      debugPrint('Photo picker failed: $e');
      if (mounted) _say("Couldn't open the camera or gallery.");
    }
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final value = double.tryParse(_value.text.trim()) ?? 0;
    final error = await itemsService.postItem(
      Item(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _title.text.trim(),
        description: _description.text.trim(),
        category: _category,
        course: _course,
        year: _year,
        condition: conditions[_condition],
        ownerName: authService.name,
        ownerInfo:
            '${authService.course} ${authService.year}, ${authService.campus}',
        type: _types[_type],
        price: _selling ? value : 0,
        worth: value,
        swapFor: _swapping && _swapFor.text.trim().isNotEmpty
            ? _swapFor.text.trim()
            : null,
        mine: true,
      ),
      photo: _photo,
      photoName: _photoName,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) return _say(error);
    // Grab the messenger first: after pop this screen's context is gone.
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(
      const SnackBar(content: Text('Posted. Find it under Profile, Active.')),
    );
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
                  _PhotoBox(
                    photo: _photo,
                    onPick: _busy ? null : _pickPhoto,
                    onRemove: _busy
                        ? null
                        : () => setState(() => _photo = _photoName = null),
                  ),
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
                    initialValue: _category,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: [
                      for (final c in categories)
                        DropdownMenuItem(value: c, child: Text(c)),
                    ],
                    onChanged: (v) =>
                        setState(() => _category = v ?? _category),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _course,
                    decoration: const InputDecoration(
                      labelText: 'Course this item is useful for',
                    ),
                    items: [
                      for (final c in itemCourses)
                        DropdownMenuItem(value: c, child: Text(c)),
                    ],
                    onChanged: (v) => setState(() => _course = v ?? _course),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _year,
                    decoration: const InputDecoration(labelText: 'Year level'),
                    items: [
                      for (final y in years)
                        DropdownMenuItem(value: y, child: Text(y)),
                    ],
                    onChanged: (v) => setState(() => _year = v ?? _year),
                  ),
                  const SizedBox(height: 20),
                  Semantics(
                    header: true,
                    child: Text('Condition', style: text.titleMedium),
                  ),
                  const SizedBox(height: 8),
                  ChoiceChipRow(
                    labels: conditions,
                    selected: _condition,
                    onSelected: (i) => setState(() => _condition = i),
                  ),
                  const SizedBox(height: 20),
                  Semantics(
                    header: true,
                    child: Text(
                      'How do you want to pass it on?',
                      style: text.titleMedium,
                    ),
                  ),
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
                      labelText: _selling
                          ? 'Price (\u20B1)'
                          : 'Estimated value (\u20B1, optional)',
                      helperText: _selling
                          ? null
                          : 'Only used for your own profile counter',
                    ),
                    validator: (v) =>
                        (_selling && double.tryParse(v ?? '') == null)
                        ? 'Enter a price'
                        : null,
                  ),
                  if (_selling) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _busy
                          ? null
                          : () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PriceInsightsScreen(),
                              ),
                            ),
                      icon: const Icon(Icons.insights),
                      label: const Text('View Retail Price Insights'),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Explore historical retail prices in USD before '
                      'deciding on your own selling price.',
                      style: TextStyle(fontSize: 12, color: AppColors.inkMuted),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Post item'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Empty box to add a photo, or a preview with a remove button.
class _PhotoBox extends StatelessWidget {
  final Uint8List? photo;
  final VoidCallback? onPick, onRemove;
  const _PhotoBox({
    required this.photo,
    required this.onPick,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final picked = photo;
    if (picked != null) {
      return Stack(
        children: [
          Semantics(
            button: true,
            label: 'Item photo. Tap to change it.',
            excludeSemantics: true,
            child: InkWell(
              onTap: onPick,
              borderRadius: BorderRadius.circular(16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.memory(
                  picked,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Positioned(
            right: 8,
            top: 8,
            child: IconButton.filledTonal(
              tooltip: 'Remove photo',
              onPressed: onRemove,
              icon: const Icon(Icons.close),
            ),
          ),
        ],
      );
    }
    return Semantics(
      button: true,
      label: 'Add a photo, optional',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onPick,
        child: Container(
          height: 110,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.teal.withValues(alpha: 0.5),
              width: 1.5,
            ),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_a_photo_outlined, color: AppColors.teal),
              SizedBox(height: 4),
              Text(
                'Add a photo (optional)',
                style: TextStyle(fontSize: 12, color: AppColors.inkMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
