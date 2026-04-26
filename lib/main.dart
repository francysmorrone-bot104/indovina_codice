import 'package:flutter/material.dart';

void main() {
  runApp(const GiocoCodiceAnna());
}

class GiocoCodiceAnna extends StatelessWidget {
  const GiocoCodiceAnna({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Indovina il Codice',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const GamePage(),
    );
  }
}

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  // Logica del gioco
  List<List<int>> allCodes = [];
  List<List<int>> remaining = [];
  List<int> currentGuess = [0, 1, 2, 3];
  int attempts = 0;
  List<Map<String, dynamic>> history = [];

  // Controller UI
  final TextEditingController _feedbackController = TextEditingController();
  String message = 'Partita iniziata. Inserisci il feedback.';
  String successMessage = '';

  @override
  void initState() {
    super.initState();
    _resetGame();
  }

  void _generateAllCodes() {
    allCodes = [];
    for (int a = 0; a <= 9; a++) {
      for (int b = 0; b <= 9; b++) {
        if (b == a) continue;
        for (int c = 0; c <= 9; c++) {
          if (c == a || c == b) continue;
          for (int d = 0; d <= 9; d++) {
            if (d == a || d == b || d == c) continue;
            allCodes.add([a, b, c, d]);
          }
        }
      }
    }
  }

  int _feedbackBetween(List<int> a, List<int> b) {
    int cnt = 0;
    for (int i = 0; i < 4; i++) {
      if (a[i] == b[i]) cnt++;
    }
    return cnt;
  }

  void _resetGame() {
    setState(() {
      _generateAllCodes();
      remaining = List.from(allCodes);
      currentGuess = [0, 1, 2, 3];
      attempts = 0;
      history = [];
      message = 'Partita iniziata. Inserisci il feedback per il tentativo.';
      successMessage = '';
      _feedbackController.clear();
    });
  }

  void _applyFeedback() {
    final int? feedback = int.tryParse(_feedbackController.text);

    if (feedback == null || feedback < 0 || feedback > 4) {
      setState(() => message = 'Inserisci un valore intero tra 0 e 4.');
      return;
    }

    setState(() {
      attempts++;
      history.insert(0, {
        'guess': List.from(currentGuess),
        'feedback': feedback,
      });

      if (feedback == 4) {
        successMessage = 'CODICE TROVATOO: $currentGuess in soli $attempts tentativi.';
        return;
      }

      List<List<int>> newRemaining = [];
      for (var code in remaining) {
        if (_feedbackBetween(currentGuess, code) == feedback) {
          newRemaining.add(code);
        }
      }

      remaining = newRemaining;

      if (remaining.isEmpty) {
        message = 'Nessuna possibilità rimasta. Controlla i feedback (scema).';
      } else {
        currentGuess = List.from(remaining[0]);
        message = 'Feedback applicato. Prossimo tentativo selezionato.';
      }
      _feedbackController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Indovina il Codice (4 cifre)'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Card Stato Corrente
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatColumn('Tentativo', currentGuess.toString()),
                    _buildStatColumn('Tentativi', attempts.toString()),
                    _buildStatColumn('Rimanenti', remaining.length.toString()),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Card Input
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text('Feedback: quante cifre in posizione giusta (0-4)?',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _feedbackController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              hintText: '0-4',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: _applyFeedback,
                          child: const Text('Invia'),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: _resetGame,
                          child: const Text('Reset'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(message, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    if (successMessage.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(successMessage,
                            style: const TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                                fontSize: 16)),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Tabella Cronologia
            const Text('Cronologia tentativi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              height: 250,
              child: ListView.separated(
                itemCount: history.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = history[index];
                  return ListTile(
                    leading: CircleAvatar(child: Text('${history.length - index}')),
                    title: Text('Codice: ${item['guess']}'),
                    trailing: Text('Feedback: ${item['feedback']}'),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            const Text('Nota: non è ancora perfetto, accontentati!!🤪',
                textAlign: TextAlign.center,
                style: TextStyle(fontStyle: FontStyle.italic)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }
}