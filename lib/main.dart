import 'package:flutter/material.dart';

void main() {
  runApp(HojeEOndeApp());
}

class HojeEOndeApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HojeÉOnde',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: FeedPage(),
    );
  }
}

class Evento {
  String nome;
  String local;
  int curtidas;
  bool confirmado;

  Evento(this.nome, this.local, this.curtidas, this.confirmado);
}

List<Evento> eventos = [
  Evento("Corrida no Farol da Barra", "Salvador", 10, false),
  Evento("Show no Rio Vermelho", "Salvador", 25, false),
  Evento("Feira gastronômica", "Pituba", 7, false),
];

class FeedPage extends StatefulWidget {
  @override
  _FeedPageState createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  void curtirEvento(int index) {
    setState(() {
      eventos[index].curtidas++;
    });
  }

  void confirmarPresenca(int index) {
    setState(() {
      eventos[index].confirmado = !eventos[index].confirmado;
    });
  }

  void adicionarEvento(String nome, String local) {
    setState(() {
      eventos.add(Evento(nome, local, 0, false));
    });
  }

  void abrirCriarEvento() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CriarEventoPage(adicionarEvento)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("HojeÉOnde")),
      floatingActionButton: FloatingActionButton(
        onPressed: abrirCriarEvento,
        child: Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: eventos.length,
        itemBuilder: (context, index) {
          return Card(
            margin: EdgeInsets.all(10),
            child: ListTile(
              title: Text(eventos[index].nome),
              subtitle: Text(eventos[index].local),
              trailing: Column(
                children: [
                  Text("👍 ${eventos[index].curtidas}"),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.thumb_up),
                        onPressed: () => curtirEvento(index),
                      ),
                      IconButton(
                        icon: Icon(
                          eventos[index].confirmado
                              ? Icons.check_circle
                              : Icons.check_circle_outline,
                        ),
                        onPressed: () => confirmarPresenca(index),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class CriarEventoPage extends StatefulWidget {
  final Function(String, String) adicionarEvento;

  CriarEventoPage(this.adicionarEvento);

  @override
  _CriarEventoPageState createState() => _CriarEventoPageState();
}

class _CriarEventoPageState extends State<CriarEventoPage> {
  final nomeController = TextEditingController();
  final localController = TextEditingController();

  void criarEvento() {
    widget.adicionarEvento(nomeController.text, localController.text);

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Criar Evento")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: nomeController,
              decoration: InputDecoration(labelText: "Nome do Evento"),
            ),
            TextField(
              controller: localController,
              decoration: InputDecoration(labelText: "Local"),
            ),
            SizedBox(height: 20),
            ElevatedButton(onPressed: criarEvento, child: Text("Criar")),
          ],
        ),
      ),
    );
  }
}
