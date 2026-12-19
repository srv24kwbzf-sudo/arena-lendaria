import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const LutaApp());

class Personagem {
  final String nome, poder, roupa;
  final Color cor, corPoder;
  final int danoPoder;
  const Personagem(this.nome, this.poder, this.roupa, this.cor, this.corPoder, this.danoPoder);
}

const personagens = [
  Personagem('Kael', 'Kamehameha', 'Kimono laranja exótico', Colors.orange, Colors.lightBlueAccent, 28),
  Personagem('Ryuuto', 'Hadouken', 'Gi branco rasgado', Colors.white, Colors.blueAccent, 22),
  Personagem('Shion', 'Meteoro de Pégaso', 'Armadura prateada', Colors.blueGrey, Colors.cyanAccent, 24),
  Personagem('Hiei', 'Leigan', 'Capa preta e bandana', Colors.black87, Colors.purpleAccent, 26),
  Personagem('Sakura', 'Flor de Cerejeira', 'Vestido rosa neon', Colors.pinkAccent, Colors.pink, 20),
  Personagem('Thorax', 'Trovão Celestial', 'Manto dourado', Colors.amber, Colors.yellowAccent, 25),
];

class LutaApp extends StatelessWidget {
  const LutaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Arena Lendária',
        theme: ThemeData.dark(useMaterial3: true),
        home: const Selecao(),
      );
}

class Selecao extends StatelessWidget {
  const Selecao({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('ARENA LENDÁRIA — escolha seu lutador')),
        body: GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, childAspectRatio: .82, crossAxisSpacing: 12, mainAxisSpacing: 12),
          itemCount: personagens.length,
          itemBuilder: (_, i) {
            final p = personagens[i];
            return InkWell(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => Luta(jogador: p))),
              child: Card(
                color: p.cor.withOpacity(.22),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  CircleAvatar(radius: 42, backgroundColor: p.cor,
                      child: Text(p.nome[0], style: const TextStyle(fontSize: 36, color: Colors.black))),
                  const SizedBox(height: 10),
                  Text(p.nome, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  Text(p.roupa, textAlign: TextAlign.center),
                  const SizedBox(height: 6),
                  Chip(label: Text(p.poder), backgroundColor: p.corPoder.withOpacity(.35)),
                ]),
              ),
            );
          },
        ),
      );
}

class Luta extends StatefulWidget {
  final Personagem jogador;
  const Luta({super.key, required this.jogador});
  @override
  State<Luta> createState() => _LutaState();
}

class _LutaState extends State<Luta> {
  late Personagem inimigo;
  int hpJ = 100, hpI = 100, energia = 0, evolucao = 0, combo = 0;
  double xJ = .18, xI = .78;
  String msg = 'Lute!';
  bool poderAtivo = false, fim = false;
  Timer? ia;

  @override
  void initState() {
    super.initState();
    final outros = personagens.where((p) => p != widget.jogador).toList();
    inimigo = outros[Random().nextInt(outros.length)];
    ia = Timer.periodic(const Duration(milliseconds: 1400), (_) {
      if (fim || !mounted) return;
      setState(() {
        xI = (xI + (Random().nextBool() ? -.05 : .03)).clamp(.45, .88);
        if (Random().nextInt(10) < 6) {
          hpJ = max(0, hpJ - (4 + Random().nextInt(7)));
          msg = '${inimigo.nome} atacou!';
        }
        energia = min(100, energia + 12);
        checarFim();
      });
    });
  }

  @override
  void dispose() { ia?.cancel(); super.dispose(); }

  void checarFim() {
    if (hpJ <= 0 || hpI <= 0) {
      fim = true;
      msg = hpI <= 0 ? '🏆 VOCÊ VENCEU!' : '💀 Você perdeu';
    }
  }

  void evoluir() {
    if (fim || energia < 100 || evolucao >= 2) { setState(() => msg = evolucao >= 2 ? 'Evolução máxima!' : 'Encha a barrinha para evoluir!'); return; }
    setState(() { energia = 0; evolucao++; hpJ = min(100, hpJ + 25);
      msg = evolucao == 1 ? '🔥 EVOLUIU! Forma Despertada!' : '🌟 EVOLUÇÃO FINAL! Poder máximo!'; });
  }

  void atacar(bool especial) {
    if (fim) return;
    if (especial && energia < 50) { setState(() => msg = 'Energia insuficiente!'); return; }
    setState(() {
      if (especial) {
        energia -= 50; poderAtivo = true;
        hpI = max(0, hpI - widget.jogador.danoPoder - evolucao * 12);
        msg = '${widget.jogador.poder.toUpperCase()}!!!';
        Timer(const Duration(milliseconds: 700), () { if (mounted) setState(() => poderAtivo = false); });
      } else {
        hpI = max(0, hpI - (5 + Random().nextInt(8)));
        energia = min(100, energia + 15);
        combo++; msg = combo >= 3 ? 'COMBO x$combo!' : 'Soco certeiro!'; if (combo >= 3) hpI = max(0, hpI - 6);
      }
      checarFim();
    });
  }

  Widget barra(String rotulo, int valor, Color cor) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$rotulo  $valor'),
          LinearProgressIndicator(value: valor / 100, minHeight: 14, color: cor,
              backgroundColor: Colors.white12),
        ],
      );

  Widget lutador(Personagem p, bool espelhado) => Column(children: [
        CircleAvatar(radius: 34, backgroundColor: p.cor,
            child: Text(p.nome[0], style: const TextStyle(fontSize: 28, color: Colors.black))),
        Container(width: 54, height: 92, margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(color: p.cor, borderRadius: BorderRadius.circular(18))),
        Text(p.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(p.roupa, style: const TextStyle(fontSize: 10), textAlign: TextAlign.center),
      ]);

  @override
  Widget build(BuildContext context) {
    final j = widget.jogador;
    return Scaffold(
      appBar: AppBar(title: Text('${j.nome} vs ${inimigo.nome}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          barra(j.nome, hpJ, Colors.greenAccent),
          const SizedBox(height: 8),
          barra(inimigo.nome, hpI, Colors.redAccent),
          const SizedBox(height: 8),
          barra('Energia / Evolução ${evolucao}/2', energia, Colors.amber),
          const SizedBox(height: 14),
          Text(msg, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Expanded(child: LayoutBuilder(builder: (_, c) => Stack(children: [
                Positioned(left: xJ * c.maxWidth, bottom: 30, child: lutador(j, false)),
                Positioned(left: xI * c.maxWidth - 70, bottom: 30, child: lutador(inimigo, true)),
                if (poderAtivo)
                  Positioned(left: xJ * c.maxWidth + 60, bottom: 110,
                      child: Container(width: c.maxWidth * .48, height: 34,
                          decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [Colors.white, j.corPoder]),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [BoxShadow(color: j.corPoder, blurRadius: 28)]))),
              ]))),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            IconButton.filled(onPressed: () => setState(() => xJ = (xJ - .06).clamp(.02, .4)),
                icon: const Icon(Icons.arrow_back)),
            IconButton.filled(onPressed: () => setState(() => xJ = (xJ + .06).clamp(.02, .4)),
                icon: const Icon(Icons.arrow_forward)),
            FilledButton(onPressed: () => atacar(false), child: const Text('👊 Soco')),
            FilledButton(style: FilledButton.styleFrom(backgroundColor: Colors.deepOrange), onPressed: evoluir, child: const Text('🔥 Evoluir')),
            FilledButton(
                style: FilledButton.styleFrom(backgroundColor: j.corPoder),
                onPressed: () => atacar(true), child: Text('⚡ ${j.poder}')),
          ]),
          if (fim)
            Padding(padding: const EdgeInsets.only(top: 12),
                child: FilledButton(onPressed: () => Navigator.pop(context),
                    child: const Text('Jogar de novo'))),
        ]),
      ),
    );
  }
}
