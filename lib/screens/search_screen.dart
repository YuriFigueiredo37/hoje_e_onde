import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/providers/auth_provider.dart';
import '../core/providers/event_provider.dart';
import '../models/event.dart';
import '../widgets/event_card.dart';
import 'event_detail_screen.dart';

enum _DateFilter { todos, hoje, estaSemana }

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  EventCategory? _selectedCategory;
  _DateFilter _dateFilter = _DateFilter.todos;
  List<Event> _results = [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _applyFilters());
  }

  void _onSearchChanged() {
    setState(() {});
    _applyFilters();
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _applyFilters() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final eventProvider = context.read<EventProvider>();
      List<Event> events;

      if (_selectedCategory != null) {
        events = await eventProvider.fetchEventsByCategoria(_selectedCategory!.name);
      } else {
        if (eventProvider.events.isEmpty) {
          await eventProvider.loadEvents();
        }
        events = List.from(eventProvider.events);
      }

      final query = _searchController.text.trim().toLowerCase();
      if (query.isNotEmpty) {
        events = events.where((event) {
          return event.titulo.toLowerCase().contains(query) ||
              event.descricao.toLowerCase().contains(query) ||
              event.local.toLowerCase().contains(query);
        }).toList();
      }

      events = events.where(_matchesDateFilter).toList();
      events.sort((a, b) => a.data.compareTo(b.data));

      if (mounted) {
        setState(() {
          _results = events;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString().replaceAll('Exception:', '').trim();
        });
      }
    }
  }

  bool _matchesDateFilter(Event event) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final eventDate = DateTime(event.data.year, event.data.month, event.data.day);

    switch (_dateFilter) {
      case _DateFilter.todos:
        return true;
      case _DateFilter.hoje:
        return eventDate == today;
      case _DateFilter.estaSemana:
        final weekEnd = today.add(const Duration(days: 7));
        return !eventDate.isBefore(today) && eventDate.isBefore(weekEnd);
    }
  }

  Future<void> _onLike(String eventId) async {
    final authProvider = context.read<AuthProvider>();
    final eventProvider = context.read<EventProvider>();

    try {
      await eventProvider.likeEvent(
        eventId,
        usuarioId: authProvider.currentUser?.id,
      );
      await _applyFilters();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buscar eventos'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar por título, descrição ou local...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _applyFilters();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text('Período:', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(width: 8),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _DateFilterChip(
                          label: 'Todos',
                          selected: _dateFilter == _DateFilter.todos,
                          onSelected: () {
                            setState(() => _dateFilter = _DateFilter.todos);
                            _applyFilters();
                          },
                        ),
                        _DateFilterChip(
                          label: 'Hoje',
                          selected: _dateFilter == _DateFilter.hoje,
                          onSelected: () {
                            setState(() => _dateFilter = _DateFilter.hoje);
                            _applyFilters();
                          },
                        ),
                        _DateFilterChip(
                          label: 'Esta semana',
                          selected: _dateFilter == _DateFilter.estaSemana,
                          onSelected: () {
                            setState(() => _dateFilter = _DateFilter.estaSemana);
                            _applyFilters();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: const Text('Todas'),
                    selected: _selectedCategory == null,
                    onSelected: (_) {
                      setState(() => _selectedCategory = null);
                      _applyFilters();
                    },
                  ),
                ),
                ...EventCategory.values.map(
                  (category) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FilterChip(
                      label: Text(category.label),
                      selected: _selectedCategory == category,
                      onSelected: (_) {
                        setState(() => _selectedCategory = category);
                        _applyFilters();
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  Widget _buildResults() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _applyFilters,
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    if (_results.isEmpty) {
      return const Center(
        child: Text('Nenhum evento encontrado com esses filtros.'),
      );
    }

    return ListView.builder(
      itemCount: _results.length,
      itemBuilder: (context, index) {
        final event = _results[index];
        return EventCard(
          event: event,
          onTap: () => _openEventDetail(event),
          onLike: () => _onLike(event.id),
        );
      },
    );
  }
}

class _DateFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _DateFilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
      ),
    );
  }
}
