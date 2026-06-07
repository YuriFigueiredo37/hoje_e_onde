import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/providers/auth_provider.dart';
import '../core/providers/event_provider.dart';
import '../models/event.dart';

class EventDetailScreen extends StatefulWidget {
  final Event event;

  const EventDetailScreen({super.key, required this.event});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  late Event _event;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _event = widget.event;
    _refreshEvent();
  }

  Future<void> _refreshEvent() async {
    setState(() => _isLoading = true);
    try {
      final updated = await context.read<EventProvider>().fetchEventById(_event.id);
      if (mounted) {
        setState(() {
          _event = updated;
          _isLoading = false;
        });
        context.read<EventProvider>().updateEventInList(updated);
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _onLike() async {
    final authProvider = context.read<AuthProvider>();
    final eventProvider = context.read<EventProvider>();

    try {
      await eventProvider.likeEvent(
        _event.id,
        usuarioId: authProvider.currentUser?.id,
      );
      final index = eventProvider.events.indexWhere((e) => e.id == _event.id);
      if (index != -1 && mounted) {
        setState(() => _event = eventProvider.events[index]);
      }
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

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do evento'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_event.imagemUrl != null && _event.imagemUrl!.isNotEmpty)
                    Image.network(
                      _event.imagemUrl!,
                      height: 220,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _buildPlaceholderImage(),
                    )
                  else
                    _buildPlaceholderImage(),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Chip(
                          label: Text(_event.categoria.label),
                          backgroundColor: Colors.blue.shade50,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _event.titulo,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 16),
                        _DetailRow(
                          icon: Icons.calendar_today,
                          label: 'Data e horário',
                          value: dateFormat.format(_event.data),
                        ),
                        const SizedBox(height: 12),
                        _DetailRow(
                          icon: Icons.location_on,
                          label: 'Local',
                          value: _event.local,
                        ),
                        if (_event.latitude != 0 || _event.longitude != 0) ...[
                          const SizedBox(height: 12),
                          _DetailRow(
                            icon: Icons.map,
                            label: 'Coordenadas',
                            value:
                                '${_event.latitude.toStringAsFixed(4)}, ${_event.longitude.toStringAsFixed(4)}',
                          ),
                        ],
                        const SizedBox(height: 20),
                        Text(
                          'Sobre o evento',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _event.descricao,
                          style: const TextStyle(fontSize: 16, height: 1.5),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            IconButton.filled(
                              onPressed: _onLike,
                              icon: Icon(
                                _event.estaCurtido ? Icons.favorite : Icons.favorite_border,
                              ),
                              style: IconButton.styleFrom(
                                backgroundColor:
                                    _event.estaCurtido ? Colors.red.shade50 : null,
                                foregroundColor:
                                    _event.estaCurtido ? Colors.red : null,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${_event.numeroCurtidas} curtidas',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(width: 24),
                            const Icon(Icons.comment_outlined),
                            const SizedBox(width: 8),
                            Text(
                              '${_event.numeroComentarios} comentários',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      height: 180,
      color: Colors.blue.shade100,
      child: Icon(Icons.event, size: 64, color: Colors.blue.shade300),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.blue),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(value, style: const TextStyle(fontSize: 15)),
            ],
          ),
        ),
      ],
    );
  }
}
