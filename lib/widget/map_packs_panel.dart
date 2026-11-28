import 'package:flutter/material.dart';
import '../services/offline_map_packs.dart';

class MapPacksPanel extends StatefulWidget {
  const MapPacksPanel({super.key});
  @override
  State<MapPacksPanel> createState() => _MapPacksPanelState();
}

class _MapPacksPanelState extends State<MapPacksPanel> {
  final maps = OfflineMapPacks.instance;
  @override
  void initState() {
    super.initState();
    maps.refreshCatalog();
  }

  String size(int bytes) => '${(bytes / 1048576).toStringAsFixed(1)} MB';
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: maps,
    builder: (_, _) => ListView(
      children: [
        const Text(
          'Mapas sin conexión',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        const Text(
          'Descarga una vez con internet. Después, el mapa, la búsqueda y las rutas funcionan con el GPS del vehículo.',
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const Icon(Icons.map_outlined),
            title: const Text('Santo Domingo'),
            subtitle: const Text('Incluido en la app · siempre disponible'),
            trailing: maps.activeId == null
                ? const Icon(Icons.check_circle)
                : TextButton(
                    onPressed: () => maps.use(null),
                    child: const Text('Usar'),
                  ),
          ),
        ),
        if (maps.loading) const LinearProgressIndicator(),
        if (maps.error != null)
          Padding(padding: const EdgeInsets.all(12), child: Text(maps.error!)),
        for (final pack in {
          ...maps.installed,
          ...{for (final p in maps.catalog) p.id: p},
        }.values)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.public),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          pack.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (maps.activeId == pack.id)
                        const Icon(Icons.check_circle),
                    ],
                  ),
                  Text(
                    '${size(pack.bytes)} de descarga · ${size(pack.installedBytes)} en el dispositivo',
                  ),
                  if (maps.downloading == pack.id) ...[
                    LinearProgressIndicator(value: maps.progress),
                    TextButton(
                      onPressed: maps.cancelDownload,
                      child: const Text('Cancelar descarga'),
                    ),
                  ] else if (maps.installed.containsKey(pack.id))
                    Wrap(
                      spacing: 12,
                      children: [
                        if (maps.installed[pack.id]!.version < pack.version)
                          FilledButton(
                            onPressed: maps.downloading == null
                                ? () => maps.download(pack)
                                : null,
                            child: const Text('Actualizar mapa'),
                          ),
                        FilledButton(
                          onPressed: () => maps.use(pack.id),
                          child: const Text('Usar este mapa'),
                        ),
                        TextButton(
                          onPressed: () => maps.remove(pack.id),
                          child: const Text('Eliminar descarga'),
                        ),
                      ],
                    )
                  else
                    FilledButton.icon(
                      onPressed: maps.downloading == null
                          ? () => maps.download(pack)
                          : null,
                      icon: const Icon(Icons.download),
                      label: const Text('Descargar'),
                    ),
                ],
              ),
            ),
          ),
        TextButton.icon(
          onPressed: maps.loading ? null : maps.refreshCatalog,
          icon: const Icon(Icons.refresh),
          label: const Text('Actualizar catálogo'),
        ),
        const Text(
          '© OpenStreetMap contributors · ODbL. Las calles, sentidos y direcciones dependen de la información disponible en OpenStreetMap.',
          style: TextStyle(fontSize: 12, color: Colors.white60),
        ),
      ],
    ),
  );
}
