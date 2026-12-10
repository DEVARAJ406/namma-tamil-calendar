import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../core/constants/cities_data.dart';
import '../../core/localization/app_strings.dart';

class CitySelectorSheet extends StatefulWidget {
  final AppState appState;
  const CitySelectorSheet({super.key, required this.appState});

  @override
  State<CitySelectorSheet> createState() => _CitySelectorSheetState();
}

class _CitySelectorSheetState extends State<CitySelectorSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final isTamil = widget.appState.isTamil;
    final s = AppStrings(isTamil);
    final filtered = CitiesData.supportedCities.where((c) {
      final q = _query.trim().toLowerCase();
      if (q.isEmpty) return true;
      return c.nameEn.toLowerCase().contains(q) ||
          c.nameTa.toLowerCase().contains(q) ||
          c.regionEn.toLowerCase().contains(q);
    }).toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                s.cityLocation,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                isTamil
                    ? 'சூரிய உதயம், அஸ்தமனம் மற்றும் இராகு காலம் உங்கள் நகரத்திற்கு ஏற்ப கணக்கிடப்படும்.'
                    : 'Sunrise, sunset, and Panchangam timings are calculated for your selected city.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: isTamil ? 'நகரத்தைத் தேடுங்கள்...' : 'Search city...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  isDense: true,
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final city = filtered[index];
                    final selected = city.id == widget.appState.selectedCityId;
                    return ListTile(
                      leading: Icon(
                        selected ? Icons.radio_button_checked : Icons.location_on_outlined,
                        color: selected
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                      title: Text(
                        city.displayName(isTamil),
                        style: TextStyle(
                          fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                      subtitle: Text(
                        '${city.displayRegion(isTamil)} • ${city.timezoneName}',
                      ),
                      trailing: selected
                          ? Icon(
                              Icons.check_circle,
                              color: Theme.of(context).colorScheme.primary,
                            )
                          : null,
                      onTap: () async {
                        await widget.appState.setCity(city.id);
                        if (context.mounted) Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
