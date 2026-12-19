import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const LutaApp());
class Boneco2D extends StatelessWidget {
  final Personagem p; final bool espelhado; final int evolucao;
  const Boneco2D({super.key, required this.p, this.espelhado = false, this.evolucao = 0});
  @override Widget build(BuildContext c) => Transform(alignment: Alignment.center,
    transform: Matrix4.identity()..scale(espelhado ? -1.0 : 1.0, 1.0),
    child: CustomPaint(size: const Size(110, 150), painter: _Boneco(p, evolucao)));
}
class _Boneco extends CustomPainter {
  final Personagem p; final int ev; _Boneco(this.p, this.ev);
  @override void paint(Canvas cv, Size s) {
    final pele = Paint()..color = const Color(0xFFF2C09A);
    final roupa = Paint()..color = p.cor;
    final escuro = Paint()..color = Colors.black87;
    if (ev > 0) cv.drawOval(const Rect.fromLTWH(5, 5, 100, 140),
      Paint()..color = (ev == 2 ? Colors.amber : Colors.deepOrange).withOpacity(0.35));
    cv.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(32, 95, 16, 45), const Radius.circular(7)), escuro);
    cv.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(62, 95, 16, 45), const Radius.circular(7)), escuro);
    cv.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(28, 48, 54, 55), const Radius.circular(14)), roupa);
    cv.drawRect(const Rect.fromLTWH(28, 82, 54, 9), Paint()..color = Colors.white70);
    cv.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(8, 55, 28, 14), const Radius.circular(7)), pele);
    cv.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(74, 55, 28, 14), const Radius.circular(7)), pele);
    cv.drawCircle(const Offset(10, 62), 10, pele);
    cv.drawCircle(const Offset(100, 62), 10, pele);
    cv.drawCircle(const Offset(55, 30), 22, pele);
    final cabelo = Path()..moveTo(33, 26)..lineTo(38, 2)..lineTo(48, 18)..lineTo(55, 0)..lineTo(63, 18)..lineTo(72, 2)..lineTo(77, 26)..close();
    cv.drawPath(cabelo, Paint()..color = ev == 2 ? Colors.amber : Colors.black);
    cv.drawCircle(const Offset(47, 32), 3, escuro);
    cv.drawCircle(const Offset(63, 32), 3, escuro);
    cv.drawArc(const Rect.fromLTWH(46, 36, 18, 10), 0.2, 2.7, false,
      Paint()..color = Colors.black..style = PaintingStyle.stroke..strokeWidth = 2);
  }
  @override bool shouldRepaint(covariant _Boneco o) => o.p != p || o.ev != ev;
}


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
  int hpJ = 100, hpI = 100, energia = 0, evolucao = 0, combo = 0, round = 1, vJ = 0, vI = 0;
  bool aguardandoFinal = false, finalFeito = false;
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
    if (hpJ > 0 && hpI > 0) return;
    if (hpI <= 0) vJ++; else vI++;
    if (vJ >= 2 || vI >= 2) {
      fim = true;
      if (vJ >= 2) { aguardandoFinal = true; msg = '⚔️ FINALIZE ELE! Aperte o movimento final!'; }
      else msg = '💀 Você perdeu a luta';
    } else {
      round++; hpJ = 100; hpI = 100; energia = 0; combo = 0;
      msg = '🏁 Round $round — LUTE!';
    }
  }

  void movimentoFinal() {
    if (!aguardandoFinal) return;
    setState(() { aguardandoFinal = false; finalFeito = true; poderAtivo = true;
      msg = '💥 ${widget.jogador.poder.toUpperCase()} FINAL!!! 🏆 VOCÊ VENCEU!'; });
    Timer(const Duration(seconds: 2), () { if (mounted) setState(() => poderAtivo = false); });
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
        Boneco2D(p: p, espelhado: espelhado, evolucao: espelhado ? 0 : evolucao),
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
          Text('Round $round  •  Vitórias: você $vJ x $vI ${inimigo.nome}', style: const TextStyle(fontWeight: FontWeight.bold)),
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
            if (aguardandoFinal) FilledButton(style: FilledButton.styleFrom(backgroundColor: Colors.red), onPressed: movimentoFinal, child: const Text('💥 FINALIZAR')),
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
