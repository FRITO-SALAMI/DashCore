import 'package:flutter/material.dart';
import '../models/local_vehicle_catalog.dart';
import '../models/vehicle_model.dart';
import '../utils/vehicle_presentation.dart';
import 'vehicle_top_view.dart';

class VehicleSelectionPanel extends StatelessWidget {
  const VehicleSelectionPanel({
    super.key,
    required this.selected,
    required this.catalog,
    required this.onSelect,
    required this.colorHex,
  });
  final Vehicle? selected;
  final List<Vehicle> catalog;
  final ValueChanged<Vehicle> onSelect;
  final String colorHex;
  @override
  Widget build(BuildContext context) {
    final current = selected ?? defaultSportVehicle;
    final models = uniqueVehicleChoices(localVehicleCatalog, catalog, current);
    final preview = Column(
      children: [
        Expanded(
          child: VehicleTopView(vehicle: current, colorHex: colorHex),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            vehicleDisplayName(current),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
    final choices = ListView.separated(
      key: const ValueKey('tutorial-vehicle-list'),
      padding: const EdgeInsets.all(4),
      itemCount: models.length,
      separatorBuilder: (_, __) => const SizedBox(height: 7),
      itemBuilder: (context, index) {
        final model = models[index], chosen = model.id == current.id;
        return Semantics(
          selected: chosen,
          button: true,
          child: Material(
            color: chosen ? const Color(0xFF123541) : const Color(0xFF101E28),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onSelect(model),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Icon(
                      chosen
                          ? Icons.check_circle
                          : Icons.directions_car_outlined,
                      color: chosen ? Colors.cyanAccent : Colors.white54,
                      size: 21,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        vehicleDisplayName(model),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
    return LayoutBuilder(
      builder: (context, bounds) => bounds.maxWidth >= 570
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 4, child: preview),
                const SizedBox(width: 16),
                Expanded(flex: 6, child: choices),
              ],
            )
          : Column(
              children: [
                SizedBox(height: bounds.maxHeight * .38, child: preview),
                Expanded(child: choices),
              ],
            ),
    );
  }
}
