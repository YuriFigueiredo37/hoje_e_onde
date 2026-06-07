import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../core/providers/event_provider.dart';
import '../core/services/location_service.dart';
import 'event_detail_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final Completer<GoogleMapController> _controller = Completer<GoogleMapController>();
  final LocationService _locationService = LocationService();
  
  // Coordenada padrão (ex: São Paulo) caso a localização falhe ou demore
  static const CameraPosition _defaultPos = CameraPosition(
    target: LatLng(-23.5505, -46.6333),
    zoom: 12,
  );

  @override
  void initState() {
    super.initState();
    _centerToUserLocation();
  }

  Future<void> _centerToUserLocation() async {
    try {
      final position = await _locationService.obterPosicaoAtual();
      final GoogleMapController controller = await _controller.future;
      controller.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(position.latitude, position.longitude),
          zoom: 14.0,
        ),
      ));
    } catch (e) {
      // Ignora erro silenciosamente, usará a posição padrão
    }
  }

  @override
  Widget build(BuildContext context) {
    final eventProvider = context.watch<EventProvider>();
    
    // Converte a lista de eventos em um Set de Markers
    final markers = eventProvider.events
        .where((e) => e.latitude != 0 && e.longitude != 0) // Garante que a coordenada é válida
        .map((event) => Marker(
              markerId: MarkerId(event.id),
              position: LatLng(event.latitude, event.longitude),
              infoWindow: InfoWindow(
                title: event.titulo,
                snippet: event.local,
                onTap: () {
                  // Abre a tela de detalhes do evento quando clica no balãozinho
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EventDetailScreen(event: event),
                    ),
                  );
                },
              ),
            ))
        .toSet();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mapa de Eventos'),
        centerTitle: true,
      ),
      body: GoogleMap(
        mapType: MapType.normal,
        initialCameraPosition: _defaultPos,
        myLocationEnabled: true, // Mostra o pontinho azul do usuário
        myLocationButtonEnabled: true, // Mostra o botão para centralizar no usuário
        markers: markers,
        onMapCreated: (GoogleMapController controller) {
          if (!_controller.isCompleted) {
            _controller.complete(controller);
          }
        },
      ),
    );
  }
}
