import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/date_format.dart';
import '../core/place_filter.dart';
import '../core/validators.dart';
import '../data/places_data.dart';
import '../models/place.dart';
import '../models/trip.dart';
import '../providers/app_state.dart';
import '../widgets/place_image.dart';
import 'trip_actions.dart';

/// Create or edit a trip: name, dates, places and estimated budget.
class TripEditScreen extends StatefulWidget {
  final Trip? trip; // null = new trip
  final List<String> initialPlaceIds;

  const TripEditScreen({
    super.key,
    this.trip,
    this.initialPlaceIds = const [],
  });

  @override
  State<TripEditScreen> createState() => _TripEditScreenState();
}

class _TripEditScreenState extends State<TripEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  DateTimeRange? _range;
  late List<String> _placeIds;

  bool get _isNew => widget.trip == null;

  @override
  void initState() {
    super.initState();
    final trip = widget.trip;
    _titleCtrl = TextEditingController(text: trip?.title ?? '');
    _range = trip == null
        ? null
        : DateTimeRange(start: trip.startDate, end: trip.endDate);
    _placeIds = List<String>.from(trip?.placeIds ?? widget.initialPlaceIds);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  int get _budget {
    var total = 0;
    for (final id in _placeIds) {
      total += placeById(id)?.price ?? 0;
    }
    return total;
  }

  Future<DateTimeRange?> _pickRange() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // Old trips may start before today, so allow their own start date.
    final first = (_range != null && _range!.start.isBefore(today))
        ? _range!.start
        : today;
    return showDateRangePicker(
      context: context,
      firstDate: first,
      lastDate: DateTime(today.year + 3, 12, 31),
      initialDateRange: _range,
      helpText: 'Select travel dates',
    );
  }

  Future<void> _addPlaces() async {
    final result = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => _PlacePickerSheet(initial: _placeIds),
    );
    if (result != null && mounted) {
      setState(() => _placeIds = result);
    }
  }

  Future<void> _save() async {
    // Stop here if the name or dates are missing/invalid.
    if (!_formKey.currentState!.validate()) return;

    final range = _range!;
    final trip = Trip(
      id: widget.trip?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: _titleCtrl.text.trim(),
      startDate: range.start,
      endDate: range.end,
      placeIds: List<String>.from(_placeIds),
    );

    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    await state.saveTrip(trip);
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(content: Text(_isNew ? 'Trip created' : 'Trip updated')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kSand,
      appBar: AppBar(
        title: Text(_isNew ? 'New trip' : 'Edit trip',
            style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          if (!_isNew)
            IconButton(
              tooltip: 'Delete trip',
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () =>
                  confirmAndDeleteTrip(context, widget.trip!, closeScreen: true),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            const _Label('Trip name'),
            TextFormField(
              controller: _titleCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: _fieldDecoration('e.g. Ella 3 day trip'),
              validator: Validators.tripName,
            ),
            const SizedBox(height: 20),
            const _Label('Dates'),
            FormField<DateTimeRange>(
              initialValue: _range,
              validator: (value) =>
              value == null ? 'Please choose your travel dates' : null,
              builder: (field) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () async {
                      final picked = await _pickRange();
                      if (picked == null || !mounted) return;
                      setState(() => _range = picked);
                      field.didChange(picked);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: field.hasError ? Colors.redAccent : kLine,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_month, color: kPrimary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _range == null
                                  ? 'Select travel dates'
                                  : formatRange(_range!.start, _range!.end),
                              style: TextStyle(
                                color: _range == null ? kMuted : kInk,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (_range != null)
                            Text('${_range!.duration.inDays + 1} days',
                                style: const TextStyle(color: kMuted)),
                        ],
                      ),
                    ),
                  ),
                  if (field.hasError)
                    Padding(
                      padding: const EdgeInsets.only(left: 12, top: 6),
                      child: Text(field.errorText!,
                          style: const TextStyle(
                              color: Colors.redAccent, fontSize: 12)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Places in this trip (${_placeIds.length})',
                    style: const TextStyle(
                        color: kInk, fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton.icon(
                  onPressed: _addPlaces,
                  icon: const Icon(Icons.add),
                  label: const Text('Add place'),
                ),
              ],
            ),
            if (_placeIds.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: kMist,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'No places yet. Tap "Add place" to build your route.',
                  style: TextStyle(color: kPrimaryDark),
                ),
              )
            else
              for (final id in _placeIds)
                if (placeById(id) != null)
                  _PlaceTile(
                    place: placeById(id)!,
                    onRemove: () => setState(() => _placeIds.remove(id)),
                  ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: kSoftShadow,
              ),
              child: Row(
                children: [
                  const Icon(Icons.payments_outlined, color: kPrimary),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text('Estimated budget (per person)',
                        style: TextStyle(color: kInk)),
                  ),
                  Text('Rs. $_budget',
                      style: const TextStyle(
                          color: kAccent,
                          fontWeight: FontWeight.w800,
                          fontSize: 16)),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: kAccent,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26)),
            ),
            onPressed: _save,
            child: Text(_isNew ? 'Save trip' : 'Save changes',
                style:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(String hint) {
    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: kMuted),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.all(16),
      border: border(kLine),
      enabledBorder: border(kLine),
      focusedBorder: border(kPrimary, 1.5),
      errorBorder: border(Colors.redAccent),
      focusedErrorBorder: border(Colors.redAccent, 1.5),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text,
          style: const TextStyle(
              color: kInk, fontSize: 16, fontWeight: FontWeight.w700)),
    );
  }
}

class _PlaceTile extends StatelessWidget {
  final Place place;
  final VoidCallback onRemove;
  const _PlaceTile({required this.place, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: kSoftShadow,
      ),
      child: Row(
        children: [
          PlaceImage(
            path: place.image,
            width: 52,
            height: 52,
            radius: 12,
            alignment: place.imageAlign,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(place.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: kInk, fontWeight: FontWeight.w700)),
                Text('${place.district} · Rs. ${place.price}',
                    style: const TextStyle(color: kMuted, fontSize: 12)),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove',
            onPressed: onRemove,
            icon: const Icon(Icons.close, color: kMuted),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet with a searchable list of destinations (multi-select).
class _PlacePickerSheet extends StatefulWidget {
  final List<String> initial;
  const _PlacePickerSheet({required this.initial});

  @override
  State<_PlacePickerSheet> createState() => _PlacePickerSheetState();
}

class _PlacePickerSheetState extends State<_PlacePickerSheet> {
  late final Set<String> _selected = {...widget.initial};
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final results = filterPlaces(kPlaces, query: _query);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.78,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text('Add places',
                        style: TextStyle(
                            color: kInk,
                            fontSize: 18,
                            fontWeight: FontWeight.w700)),
                  ),
                  Text('${_selected.length} selected',
                      style: const TextStyle(color: kMuted)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Search places',
                  prefixIcon: const Icon(Icons.search, color: kPrimary),
                  filled: true,
                  fillColor: kField,
                  contentPadding: EdgeInsets.zero,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? const Center(
                  child: Text('No places match',
                      style: TextStyle(color: kMuted)))
                  : ListView(
                children: [
                  for (final p in results)
                    CheckboxListTile(
                      value: _selected.contains(p.id),
                      activeColor: kPrimary,
                      controlAffinity: ListTileControlAffinity.trailing,
                      onChanged: (checked) => setState(() {
                        if (checked == true) {
                          _selected.add(p.id);
                        } else {
                          _selected.remove(p.id);
                        }
                      }),
                      secondary: PlaceImage(
                        path: p.image,
                        width: 48,
                        height: 48,
                        radius: 12,
                        alignment: p.imageAlign,
                      ),
                      title: Text(p.name),
                      subtitle: Text('${p.district} · Rs. ${p.price}'),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: kAccent,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.pop(context, _selected.toList()),
                  child: const Text('Done'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}