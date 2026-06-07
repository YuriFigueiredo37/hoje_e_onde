import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/providers/auth_provider.dart';
import '../core/providers/event_provider.dart';
import '../models/event.dart';
import '../models/user.dart';
import 'event_detail_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onNavigateToCreateEvent;

  const ProfileScreen({super.key, this.onNavigateToCreateEvent});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<Event> _myEvents = [];
  bool _isLoadingEvents = false;
  String? _eventsError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadMyEvents());
  }

  Future<void> _loadMyEvents() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    setState(() {
      _isLoadingEvents = true;
      _eventsError = null;
    });

    try {
      final events = await context.read<EventProvider>().fetchEventsByOrganizador(user.id);
      if (mounted) {
        setState(() {
          _myEvents = events;
          _isLoadingEvents = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingEvents = false;
          _eventsError = e.toString().replaceAll('Exception:', '').trim();
        });
      }
    }
  }

  void _logout() {
    context.read<AuthProvider>().logout();
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  String _userTypeLabel(UserType type) {
    return type == UserType.organizer ? 'Organizador' : 'Usuário';
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Perfil')),
        body: const Center(child: Text('Usuário não autenticado.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meu perfil'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadMyEvents,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.blue.shade100,
                      child: Text(
                        user.nome.isNotEmpty ? user.nome[0].toUpperCase() : '?',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user.nome,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(user.email, style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 8),
                    Chip(
                      label: Text(_userTypeLabel(user.tipoUsuario)),
                      avatar: Icon(
                        user.tipoUsuario == UserType.organizer
                            ? Icons.event_available
                            : Icons.person,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: widget.onNavigateToCreateEvent,
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('Cadastrar novo evento'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout),
              label: const Text('Sair da conta'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Meus eventos',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            if (_isLoadingEvents)
              const Center(child: CircularProgressIndicator())
            else if (_eventsError != null)
              Text(_eventsError!, style: const TextStyle(color: Colors.red))
            else if (_myEvents.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('Você ainda não cadastrou nenhum evento.'),
                ),
              )
            else
              ..._myEvents.map(
                (event) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.event),
                    title: Text(event.titulo),
                    subtitle: Text('${dateFormat.format(event.data)} · ${event.local}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EventDetailScreen(event: event),
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
