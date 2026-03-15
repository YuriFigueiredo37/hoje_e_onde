import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/event_provider.dart';
import '../widgets/event_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('HojeÉOnde'),
      ),
      body: Consumer<EventProvider>(
        builder: (context, eventProvider, child) {
          final events = eventProvider.events;

          return ListView.builder(
            itemCount: events.length,
            itemBuilder: (context, index) {
              return EventCard(
                event: events[index],
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(
                            'Detalhes do evento: ${events[index].titulo}')),
                  );
                },
                onLike: () {
                  eventProvider.likeEvent(events[index].id);
                },
              );
            },
          );
        },
      ),
    );
  }
}
