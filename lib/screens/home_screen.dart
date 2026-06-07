import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/providers/auth_provider.dart';
import '../core/providers/event_provider.dart';
import '../core/services/location_service.dart';
import '../models/event.dart';
import '../widgets/event_card.dart';
import 'event_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final LocationService _locationService = LocationService();
  bool _useGps = false;
  EventCategory? _selectedCategory;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EventProvider>().loadEvents();
    });
  }

  void _toggleGps(bool value) async {
    setState(() {
      _useGps = value;
    });

    if (value) {
      setState(() => _loadingLocation = true);
      try {
        final position = await _locationService.obterPosicaoAtual();
        setState(() {
          _lat = position.latitude;
          _lng = position.longitude;
          _loadingLocation = false;
        });
      } catch (e) {
        setState(() {
          _useGps = false;
          _loadingLocation = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString().replaceAll('Exception:', '').trim()),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } else {
      setState(() {
        _lat = null;
        _lng = null;
      });
    }

    if (mounted) {
      context.read<EventProvider>().loadEvents(
        lat: _lat,
        lng: _lng,
        categoria: _selectedCategory?.name,
      );
    }
  }

  void _toggleCategory(EventCategory? category) {
    setState(() {
      _selectedCategory = category;
    });
    context.read<EventProvider>().loadEvents(
      lat: _lat,
      lng: _lng,
      categoria: _selectedCategory?.name,
    );
  }

  Future<void> _onLike(String eventId) async {
    final authProvider = context.read<AuthProvider>();
    final eventProvider = context.read<EventProvider>();

    try {
      await eventProvider.likeEvent(
        eventId,
        usuarioId: authProvider.currentUser?.id,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception:', '').trim()),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _openEventDetail(Event event) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EventDetailScreen(event: event),
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FilterChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_loadingLocation)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    const Text('📍'),
                  const SizedBox(width: 4),
                  const Text('Próximos'),
                ],
              ),
              selected: _useGps,
              onSelected: _loadingLocation ? null : _toggleGps,
              selectedColor: Colors.blue.shade100,
            ),
          ),
          ...EventCategory.values.map((category) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: FilterChip(
                label: Text('${category.icon} ${category.label}'),
                selected: _selectedCategory == category,
                onSelected: (selected) {
                  _toggleCategory(selected ? category : null);
                },
                selectedColor: Colors.blue.shade100,
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildEventsList(EventProvider eventProvider) {
    if (eventProvider.isLoading && eventProvider.events.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (eventProvider.errorMessage != null && eventProvider.events.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
              const SizedBox(height: 16),
              Text(
                eventProvider.errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: eventProvider.loadEvents,
                icon: const Icon(Icons.refresh),
                label: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    final events = eventProvider.events;

    if (events.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Nenhum evento encontrado.'),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: eventProvider.loadEvents,
              icon: const Icon(Icons.refresh),
              label: const Text('Atualizar'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: eventProvider.loadEvents,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: events.length,
        itemBuilder: (context, index) {
          return EventCard(
            event: events[index],
            onTap: () => _openEventDetail(events[index]),
            onLike: () => _onLike(events[index].id),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('HojeÉOnde'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildFilters(),
          Expanded(
            child: Consumer<EventProvider>(
              builder: (context, eventProvider, child) {
                return _buildEventsList(eventProvider);
              },
            ),
          ),
        ],
      ),
    );
  }
}
