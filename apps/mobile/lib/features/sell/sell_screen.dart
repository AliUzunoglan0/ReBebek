
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/api.dart';
import '../../core/auth.dart';
import '../../core/data.dart';
import '../../core/format.dart';
import '../../core/models.dart';
import '../../widgets/common.dart';

/// Hazır yaş aralıkları (ay). Kullanıcıya serbest sayı girdirmekten daha kolay.
const _ageRanges = [(0, 3), (3, 6), (6, 12), (12, 18), (18, 24), (24, 36), (36, 60), (60, 96), (96, 144)];

class _PickedPhoto {
  _PickedPhoto(this.bytes);
  final Uint8List bytes;
  String? url;
  bool failed = false;
}

class SellScreen extends ConsumerStatefulWidget {
  const SellScreen({super.key});

  @override
  ConsumerState<SellScreen> createState() => _SellScreenState();
}

class _SellScreenState extends ConsumerState<SellScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _price = TextEditingController();
  final _size = TextEditingController();
  final _city = TextEditingController();
  final _district = TextEditingController();
  final _photos = <_PickedPhoto>[];
  String _type = 'SALE';
  String? _categoryId;
  (int, int) _age = _ageRanges[2];
  String _condition = 'VERY_GOOD';
  String _delivery = 'HAND';
  String _gender = 'UNISEX';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final me = ref.read(authProvider).me;
    _city.text = me?.city ?? '';
    _district.text = me?.district ?? '';
  }

  @override
  void dispose() {
    for (final c in [_title, _description, _price, _size, _city, _district]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pick() async {
    final files = await ImagePicker().pickMultiImage(maxWidth: 2000, imageQuality: 85, limit: 8 - _photos.length);
    for (final f in files.take(8 - _photos.length)) {
      final p = _PickedPhoto(await f.readAsBytes());
      setState(() => _photos.add(p));
      _upload(p, f.name);
    }
  }

  Future<void> _upload(_PickedPhoto p, String name) async {
    try {
      p.url = await ref.read(apiProvider).uploadImage(p.bytes, name);
    } catch (e) {
      p.failed = true;
      if (mounted) context.toastError(e);
    }
    if (mounted) setState(() {});
  }

  Future<void> _publish() async {
    final l = context.l;
    if (!_form.currentState!.validate()) return;
    if (_photos.isEmpty) return context.toast(l.photoRequired);
    if (_photos.any((p) => p.url == null && !p.failed)) return context.toast(l.uploading);
    setState(() => _busy = true);
    try {
      final body = <String, dynamic>{
        'type': _type,
        'categoryId': _categoryId,
        'title': _title.text.trim(),
        'description': _description.text.trim(),
        'condition': _condition,
        'ageMinMonths': _age.$1,
        'ageMaxMonths': _age.$2,
        'gender': _gender,
        'delivery': _delivery,
        'city': _city.text.trim(),
        'district': _district.text.trim(),
        'photos': [for (final p in _photos) if (p.url != null) p.url],
        if (_size.text.trim().isNotEmpty) 'size': _size.text.trim(),
        if (_type == 'SALE') 'price': (double.parse(_price.text.replaceAll(',', '.')) * 100).round(),
      };
      final created = await ref.read(apiProvider).post<Json>('/listings', body);
      ref.invalidate(myListingsProvider);
      if (!mounted) return;
      context.toast(l.published);
      context.go('/listing/${created['id']}');
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _required(String? v) => (v == null || v.trim().isEmpty) ? context.l.requiredField : null;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final categories = ref.watch(categoriesProvider).value ?? const <Category>[];
    final leaves = [for (final c in categories) ...(c.children.isEmpty ? [c] : c.children)];
    final t = Theme.of(context).textTheme;
    Widget label(String s) => Padding(padding: const EdgeInsets.only(top: 18, bottom: 8), child: Text(s, style: t.titleSmall));

    return Scaffold(
      appBar: AppBar(title: Text(l.sellTitle)),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
          SizedBox(
            height: 96,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              if (_photos.length < 8)
                _AddPhoto(onTap: _pick, label: l.addPhoto, count: l.photosCount(_photos.length)),
              for (final (i, p) in _photos.indexed)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Stack(children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.memory(p.bytes, width: 96, height: 96, fit: BoxFit.cover),
                    ),
                    if (p.url == null && !p.failed)
                      const Positioned.fill(child: Center(child: CircularProgressIndicator())),
                    if (p.failed)
                      const Positioned.fill(child: Center(child: Icon(Icons.error_rounded, color: AppColors.primaryDark))),
                    if (i == 0) Positioned(left: 4, bottom: 4, child: Pill(l.coverPhoto, bg: AppColors.surface, fg: AppColors.ink)),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: IconButton(
                        tooltip: l.cancel,
                        visualDensity: VisualDensity.compact,
                        style: IconButton.styleFrom(backgroundColor: AppColors.surface),
                        onPressed: () => setState(() => _photos.removeAt(i)),
                        icon: const Icon(Icons.close_rounded, size: 16),
                      ),
                    ),
                  ]),
                ),
            ]),
          ),
          label(l.listingType),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'SALE', label: Text(l.typeSaleHelp), icon: const Icon(Icons.sell_rounded)),
              ButtonSegment(value: 'GIFT', label: Text(l.typeGiftHelp), icon: const Icon(Icons.card_giftcard_rounded)),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          const SizedBox(height: 16),
          TextFormField(controller: _title, maxLength: 80, decoration: InputDecoration(labelText: l.titleLabel),
              validator: (v) => (v ?? '').trim().length < 3 ? l.requiredField : null),
          TextFormField(controller: _description, maxLength: 2000, minLines: 3, maxLines: 6,
              decoration: InputDecoration(labelText: l.descriptionLabel),
              validator: (v) => (v ?? '').trim().length < 10 ? l.requiredField : null),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _categoryId,
            isExpanded: true,
            decoration: InputDecoration(labelText: l.categoryLabel),
            items: [for (final c in leaves) DropdownMenuItem(value: c.id, child: Text(c.name))],
            onChanged: (v) => setState(() => _categoryId = v),
            validator: (v) => v == null ? l.requiredField : null,
          ),
          if (_type == 'SALE') ...[
            const SizedBox(height: 16),
            TextFormField(
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              decoration: InputDecoration(labelText: l.priceLabel, suffixText: '₺'),
              validator: (v) {
                final n = double.tryParse((v ?? '').replaceAll(',', '.'));
                return n == null || n < 1 ? l.requiredField : null;
              },
            ),
          ],
          label(l.ageRangeLabel),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final r in _ageRanges)
              ChoiceChip(label: Text(formatAge(l, r.$1, r.$2)), selected: _age == r, onSelected: (_) => setState(() => _age = r)),
          ]),
          const SizedBox(height: 16),
          TextFormField(controller: _size, maxLength: 20, decoration: InputDecoration(labelText: l.sizeLabel)),
          label(l.conditionLabel),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final c in ['NEW_WITH_TAGS', 'VERY_GOOD', 'GOOD', 'USED'])
              ChoiceChip(label: Text(conditionLabel(l, c)), selected: _condition == c, onSelected: (_) => setState(() => _condition = c)),
          ]),
          label(l.factGender),
          Wrap(spacing: 8, children: [
            for (final g in ['GIRL', 'BOY', 'UNISEX'])
              ChoiceChip(label: Text(genderLabel(l, g)), selected: _gender == g, onSelected: (_) => setState(() => _gender = g)),
          ]),
          label(l.deliveryLabel),
          Wrap(spacing: 8, children: [
            for (final d in ['HAND', 'SHIPPING', 'BOTH'])
              ChoiceChip(label: Text(deliveryLabel(l, d)), selected: _delivery == d, onSelected: (_) => setState(() => _delivery = d)),
          ]),
          const SizedBox(height: 16),
          Row(spacing: 12, children: [
            Expanded(child: TextFormField(controller: _city, decoration: InputDecoration(labelText: l.cityLabel), validator: _required)),
            Expanded(child: TextFormField(controller: _district, decoration: InputDecoration(labelText: l.districtLabel), validator: _required)),
          ]),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _busy ? null : _publish,
            child: _busy ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Text(l.publish),
          ),
        ]),
      ),
    );
  }
}

class _AddPhoto extends StatelessWidget {
  const _AddPhoto({required this.onTap, required this.label, required this.count});
  final VoidCallback onTap;
  final String label, count;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 96,
          decoration: BoxDecoration(
            color: AppColors.primaryTint,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary, width: 1.5),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.add_a_photo_rounded, color: AppColors.primaryDark),
            Text(label, style: const TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.w800, fontSize: 12)),
            Text(count, style: const TextStyle(color: AppColors.primaryDark, fontSize: 11)),
          ]),
        ),
      );
}
