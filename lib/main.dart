import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const LutaApp());

class Personagem {
  final String nome, poder, roupa, foto;
  final Color cor, corPoder;
  final int danoPoder;
  const Personagem(this.nome, this.poder, this.roupa, this.foto, this.cor, this.corPoder, this.danoPoder);
}

const personagens = [
  Personagem('Kuro-Maru', 'Corte Ferrugem', 'Poncho amarelo rasgado, wakizashi serrilhada', 'assets/kuro.jpg', Color(0xFF8A6D2F), Colors.orangeAccent, 26),
  Personagem('Zahara', 'Lâmina das Dunas', 'Duelista nômade, cimitarra', 'assets/zahara.jpg', Color(0xFFB08954), Colors.amberAccent, 24),
  Personagem('Bran', 'Coração de Latão', 'Armadura de latão, espada grande', 'assets/bran.jpg', Color(0xFF7A5A2E), Colors.yellowAccent, 28),
  Personagem('Soraia', 'Neon Duplo', 'Máscara branca, duas lâminas neon', 'assets/soraia.jpg', Color(0xFF20313A), Colors.cyanAccent, 25),
  Personagem('Oakhaven', 'Corrente Viva', 'Gladiador, espada-chicote segmentada', 'assets/oakhaven.jpg', Color(0xFF6E4A2F), Colors.deepOrangeAccent, 27),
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
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, childAspectRatio: .72, crossAxisSpacing: 12, mainAxisSpacing: 12),
          itemCount: personagens.length,
          itemBuilder: (_, i) {
            final p = personagens[i];
            return InkWell(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Luta(jogador: p))),
              child: Card(
                clipBehavior: Clip.antiAlias,
                color: p.cor.withOpacity(.25),
                child: Column(children: [
                  Expanded(child: Image.asset(p.foto, fit: BoxFit.cover, width: double.infinity)),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(children: [
                      Text(p.nome, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      Text(p.roupa, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11)),
                      const SizedBox(height: 4),
                      Chip(label: Text('⚡ ${p.poder}'), backgroundColor: p.corPoder.withOpacity(.35)),
                    ]),
                  ),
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
  int round = 1, vJ = 0, vI = 0;
  double xJ = .16, xI = .72, yJ = 0, yI = 0, vyJ = 0;
  bool poderAtivo = false, fim = false, aguardandoFinal = false;
  bool defendendo = false, agachado = false, atacandoJ = false, atacandoI = false;
  int golpeJ = 0, golpeI = 0, flashI = 0, flashJ = 0; // 0 parado 1 soco 2 chute 3 especial
  String msg = 'Round 1 — LUTE!';
  Timer? loop;
  int tick = 0;
  final foco = FocusNode();

  @override
  void initState() {
    super.initState();
    final outros = personagens.where((p) => p != widget.jogador).toList();
    inimigo = outros[Random().nextInt(outros.length)];
    loop = Timer.periodic(const Duration(milliseconds: 33), (_) {
      if (!mounted || fim) return;
      tick++;
      setState(() {
        if (flashI > 0) flashI--; if (flashJ > 0) flashJ--;
        if (yJ > 0 || vyJ > 0) { yJ += vyJ; vyJ -= 6; if (yJ <= 0) { yJ = 0; vyJ = 0; } }
        final dist = (xI - xJ).abs();
        if (tick % 18 == 0) {
          final r = Random().nextInt(10);
          if (dist > .34) xI = (xI - .05).clamp(.45, .88);
          else if (r < 2) xI = (xI + .05).clamp(.45, .88);
          if (r == 8 && yI == 0) yI = 70;
          if (r < 5 && dist < .42) {
            atacandoI = true; golpeI = 1 + Random().nextInt(2); flashJ = 6;
            Timer(const Duration(milliseconds: 280), () { if (mounted) setState(() { atacandoI = false; golpeI = 0; }); });
            hpJ = max(0, hpJ - (defendendo ? 1 : (4 + Random().nextInt(7))));
            msg = defendendo ? '🛡️ Defendeu!' : '${inimigo.nome} atacou!';
            energia = min(100, energia + 10);
            checarFim();
          }
        }
        if (yI > 0) yI = max(0, yI - 7);
      });
    });
  }

  @override
  void dispose() { loop?.cancel(); foco.dispose(); super.dispose(); }

  void checarFim() {
    if (hpJ > 0 && hpI > 0) return;
    if (hpI <= 0) vJ++; else vI++;
    if (vJ >= 2 || vI >= 2) {
      fim = true;
      if (vJ >= 2) { aguardandoFinal = true; msg = '⚔️ FINALIZE ELE!'; }
      else msg = '💀 Você perdeu a luta';
    } else {
      round++; hpJ = 100; hpI = 100; energia = 0; combo = 0; xJ = .16; xI = .72;
      msg = '🏁 Round $round — LUTE!';
    }
  }

  void evoluir() {
    if (fim || energia < 100 || evolucao >= 2) {
      setState(() => msg = evolucao >= 2 ? 'Evolução máxima!' : 'Encha a barrinha para evoluir!');
      return;
    }
    setState(() {
      energia = 0; evolucao++; hpJ = min(100, hpJ + 25);
      msg = evolucao == 1 ? '🔥 EVOLUIU! Forma Despertada!' : '🌟 EVOLUÇÃO FINAL!';
    });
  }

  void atacar(bool especial) {
    if (fim) return;
    if (especial && energia < 50) { setState(() => msg = 'Energia insuficiente!'); return; }
    setState(() {
      atacandoJ = true; golpeJ = especial ? 3 : (combo % 2 == 0 ? 1 : 2); flashI = 6;
      Timer(const Duration(milliseconds: 280), () { if (mounted) setState(() { atacandoJ = false; golpeJ = 0; }); });
      final dist = (xI - xJ).abs();
      if (especial) {
        energia -= 50; poderAtivo = true;
        hpI = max(0, hpI - widget.jogador.danoPoder - evolucao * 12);
        msg = '${widget.jogador.poder.toUpperCase()}!!!';
        Timer(const Duration(milliseconds: 700), () { if (mounted) setState(() => poderAtivo = false); });
      } else if (dist > .45) {
        msg = 'Longe demais! Aproxime-se 👉';
      } else {
        hpI = max(0, hpI - (5 + Random().nextInt(8)) - (agachado ? 3 : 0));
        energia = min(100, energia + 15);
        combo++;
        msg = combo >= 3 ? 'COMBO x$combo!' : (agachado ? 'Rasteira!' : 'Golpe certeiro!');
        if (combo >= 3) hpI = max(0, hpI - 6);
      }
      checarFim();
    });
  }

  void movimentoFinal() {
    if (!aguardandoFinal) return;
    setState(() {
      aguardandoFinal = false; poderAtivo = true;
      msg = '💥 ${widget.jogador.poder.toUpperCase()} FINAL!!! 🏆 VOCÊ VENCEU!';
    });
    Timer(const Duration(seconds: 2), () { if (mounted) setState(() => poderAtivo = false); });
  }

  void tecla(KeyEvent e) {
    if (e is! KeyDownEvent) return;
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.arrowLeft) setState(() => xJ = (xJ - .05).clamp(.02, .55));
    if (k == LogicalKeyboardKey.arrowRight) setState(() => xJ = (xJ + .05).clamp(.02, .55));
    if (k == LogicalKeyboardKey.arrowUp && yJ == 0) setState(() => vyJ = 26);
    if (k == LogicalKeyboardKey.arrowDown) setState(() => agachado = !agachado);
    if (k == LogicalKeyboardKey.keyA) atacar(false);
    if (k == LogicalKeyboardKey.keyS) atacar(true);
    if (k == LogicalKeyboardKey.keyD) setState(() => defendendo = !defendendo);
  }

  Widget barra(String rotulo, int valor, Color cor) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$rotulo  $valor'),
          LinearProgressIndicator(value: valor / 100, minHeight: 14, color: cor, backgroundColor: Colors.white12),
        ],
      );

  Widget lutador(Personagem p, bool espelhado, double y, bool atacando, bool agach) {
    final golpe = espelhado ? golpeI : golpeJ;
    final flash = espelhado ? flashJ : flashI;
    final idle = sin(tick / 5) * 5;                       // bounce de fliperama
    final balanco = sin(tick / 9) * 0.035;                // balanço do corpo
    final avanco = golpe == 1 ? 34.0 : golpe == 2 ? 22.0 : golpe == 3 ? 14.0 : 0.0;
    final inclinacao = golpe == 1 ? 0.16 : golpe == 2 ? -0.12 : golpe == 3 ? 0.08 : balanco;
    final escalaY = agach ? .7 : (golpe == 2 ? 1.04 : 1.0);
    return Transform.translate(
      offset: Offset(espelhado ? -avanco : avanco, -y - idle),
      child: Column(children: [
        if (!espelhado && evolucao > 0)
          Text(evolucao == 2 ? '🌟' : '🔥', style: const TextStyle(fontSize: 22)),
        Transform.rotate(
          angle: espelhado ? -inclinacao : inclinacao,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(
                  color: flash > 0 ? Colors.white : p.corPoder.withOpacity(atacando ? .95 : .4),
                  blurRadius: flash > 0 ? 42 : atacando ? 36 : 14)],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Transform(
                alignment: Alignment.bottomCenter,
                transform: Matrix4.identity()..scale(espelhado ? -1.0 : 1.0, escalaY),
                child: ColorFiltered(
                  colorFilter: ColorFilter.mode(
                      flash > 0 ? Colors.white.withOpacity(.55) : Colors.transparent,
                      BlendMode.srcATop),
                  child: Image.asset(p.foto, width: 118, height: 205, fit: BoxFit.cover),
                ),
              ),
            ),
          ),
        ),
        if (golpe > 0)
          Text(golpe == 1 ? '👊' : golpe == 2 ? '🦵' : '⚡',
              style: const TextStyle(fontSize: 26)),
        Text(p.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
      ]),
    );
  }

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
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, childAspectRatio: .72, crossAxisSpacing: 12, mainAxisSpacing: 12),
          itemCount: personagens.length,
          itemBuilder: (_, i) {
            final p = personagens[i];
            return InkWell(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Luta(jogador: p))),
              child: Card(
                clipBehavior: Clip.antiAlias,
                color: p.cor.withOpacity(.25),
                child: Column(children: [
                  Expanded(child: Image.asset(p.foto, fit: BoxFit.cover, width: double.infinity)),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(children: [
                      Text(p.nome, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      Text(p.roupa, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11)),
                      const SizedBox(height: 4),
                      Chip(label: Text('⚡ ${p.poder}'), backgroundColor: p.corPoder.withOpacity(.35)),
                    ]),
                  ),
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
  int round = 1, vJ = 0, vI = 0;
  double xJ = .16, xI = .72, yJ = 0, yI = 0, vyJ = 0;
  bool poderAtivo = false, fim = false, aguardandoFinal = false;
  bool defendendo = false, agachado = false, atacandoJ = false, atacandoI = false;
  int golpeJ = 0, golpeI = 0, flashI = 0, flashJ = 0; // 0 parado 1 soco 2 chute 3 especial
  String msg = 'Round 1 — LUTE!';
  Timer? loop;
  int tick = 0;
  final foco = FocusNode();

  @override
  void initState() {
    super.initState();
    final outros = personagens.where((p) => p != widget.jogador).toList();
    inimigo = outros[Random().nextInt(outros.length)];
    loop = Timer.periodic(const Duration(milliseconds: 33), (_) {
      if (!mounted || fim) return;
      tick++;
      setState(() {
        if (flashI > 0) flashI--; if (flashJ > 0) flashJ--;
        if (yJ > 0 || vyJ > 0) { yJ += vyJ; vyJ -= 6; if (yJ <= 0) { yJ = 0; vyJ = 0; } }
        final dist = (xI - xJ).abs();
        if (tick % 18 == 0) {
          final r = Random().nextInt(10);
          if (dist > .34) xI = (xI - .05).clamp(.45, .88);
          else if (r < 2) xI = (xI + .05).clamp(.45, .88);
          if (r == 8 && yI == 0) yI = 70;
          if (r < 5 && dist < .42) {
            atacandoI = true; golpeI = 1 + Random().nextInt(2); flashJ = 6;
            Timer(const Duration(milliseconds: 280), () { if (mounted) setState(() { atacandoI = false; golpeI = 0; }); });
            hpJ = max(0, hpJ - (defendendo ? 1 : (4 + Random().nextInt(7))));
            msg = defendendo ? '🛡️ Defendeu!' : '${inimigo.nome} atacou!';
            energia = min(100, energia + 10);
            checarFim();
          }
        }
        if (yI > 0) yI = max(0, yI - 7);
      });
    });
  }

  @override
  void dispose() { loop?.cancel(); foco.dispose(); super.dispose(); }

  void checarFim() {
    if (hpJ > 0 && hpI > 0) return;
    if (hpI <= 0) vJ++; else vI++;
    if (vJ >= 2 || vI >= 2) {
      fim = true;
      if (vJ >= 2) { aguardandoFinal = true; msg = '⚔️ FINALIZE ELE!'; }
      else msg = '💀 Você perdeu a luta';
    } else {
      round++; hpJ = 100; hpI = 100; energia = 0; combo = 0; xJ = .16; xI = .72;
      msg = '🏁 Round $round — LUTE!';
    }
  }

  void evoluir() {
    if (fim || energia < 100 || evolucao >= 2) {
      setState(() => msg = evolucao >= 2 ? 'Evolução máxima!' : 'Encha a barrinha para evoluir!');
      return;
    }
    setState(() {
      energia = 0; evolucao++; hpJ = min(100, hpJ + 25);
      msg = evolucao == 1 ? '🔥 EVOLUIU! Forma Despertada!' : '🌟 EVOLUÇÃO FINAL!';
    });
  }

  void atacar(bool especial) {
    if (fim) return;
    if (especial && energia < 50) { setState(() => msg = 'Energia insuficiente!'); return; }
    setState(() {
      atacandoJ = true; golpeJ = especial ? 3 : (combo % 2 == 0 ? 1 : 2); flashI = 6;
      Timer(const Duration(milliseconds: 280), () { if (mounted) setState(() { atacandoJ = false; golpeJ = 0; }); });
      final dist = (xI - xJ).abs();
      if (especial) {
        energia -= 50; poderAtivo = true;
        hpI = max(0, hpI - widget.jogador.danoPoder - evolucao * 12);
        msg = '${widget.jogador.poder.toUpperCase()}!!!';
        Timer(const Duration(milliseconds: 700), () { if (mounted) setState(() => poderAtivo = false); });
      } else if (dist > .45) {
        msg = 'Longe demais! Aproxime-se 👉';
      } else {
        hpI = max(0, hpI - (5 + Random().nextInt(8)) - (agachado ? 3 : 0));
        energia = min(100, energia + 15);
        combo++;
        msg = combo >= 3 ? 'COMBO x$combo!' : (agachado ? 'Rasteira!' : 'Golpe certeiro!');
        if (combo >= 3) hpI = max(0, hpI - 6);
      }
      checarFim();
    });
  }

  void movimentoFinal() {
    if (!aguardandoFinal) return;
    setState(() {
      aguardandoFinal = false; poderAtivo = true;
      msg = '💥 ${widget.jogador.poder.toUpperCase()} FINAL!!! 🏆 VOCÊ VENCEU!';
    });
    Timer(const Duration(seconds: 2), () { if (mounted) setState(() => poderAtivo = false); });
  }

  void tecla(KeyEvent e) {
    if (e is! KeyDownEvent) return;
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.arrowLeft) setState(() => xJ = (xJ - .05).clamp(.02, .55));
    if (k == LogicalKeyboardKey.arrowRight) setState(() => xJ = (xJ + .05).clamp(.02, .55));
    if (k == LogicalKeyboardKey.arrowUp && yJ == 0) setState(() => vyJ = 26);
    if (k == LogicalKeyboardKey.arrowDown) setState(() => agachado = !agachado);
    if (k == LogicalKeyboardKey.keyA) atacar(false);
    if (k == LogicalKeyboardKey.keyS) atacar(true);
    if (k == LogicalKeyboardKey.keyD) setState(() => defendendo = !defendendo);
  }

  Widget barra(String rotulo, int valor, Color cor) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$rotulo  $valor'),
          LinearProgressIndicator(value: valor / 100, minHeight: 14, color: cor, backgroundColor: Colors.white12),
        ],
      );

  Widget lutador(Personagem p, bool espelhado, double y, bool atacando, bool agach) {
    final idle = sin(tick / 6) * 4;
    final avanco = atacando ? 26.0 : 0.0;
    return Transform.translate(
      offset: Offset(espelhado ? -avanco : avanco, -y - idle),
      child: Column(children: [
        if (!espelhado && evolucao > 0)
          Text(evolucao == 2 ? '🌟' : '🔥', style: const TextStyle(fontSize: 22)),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(color: p.corPoder.withOpacity(atacando ? .9 : .35), blurRadius: atacando ? 34 : 14)],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()..scale(espelhado ? -1.0 : 1.0, agach ? .72 : 1.0),
              child: Image.asset(p.foto, width: 118, height: 205, fit: BoxFit.cover),
            ),
          ),
        ),
        Text(p.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final j = widget.jogador;
    return Scaffold(
      appBar: AppBar(title: Text('${j.nome} vs ${inimigo.nome}')),
      body: KeyboardListener(
        focusNode: foco,
        autofocus: true,
        onKeyEvent: tecla,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(children: [
            barra(j.nome, hpJ, Colors.greenAccent),
            const SizedBox(height: 6),
            barra(inimigo.nome, hpI, Colors.redAccent),
            const SizedBox(height: 6),
            barra('Energia / Evolução $evolucao/2', energia, Colors.amber),
            Text('Round $round  •  Vitórias: você $vJ x $vI ${inimigo.nome}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(msg, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            Expanded(
              child: LayoutBuilder(builder: (_, c) => Stack(children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter, end: Alignment.bottomCenter,
                            colors: [Color(0xFF1A1026), Color(0xFF3A1F14), Color(0xFF120B08)],
                          ),
                        ),
                      ),
                    ),
                    Positioned(left: 0, right: 0, bottom: 26,
                        child: Container(height: 4, color: Colors.amber.withOpacity(.5))),
                    Positioned(left: xJ * c.maxWidth, bottom: 30,
                        child: lutador(j, false, yJ, atacandoJ, agachado)),
                    Positioned(left: xI * c.maxWidth - 90, bottom: 30,
                        child: lutador(inimigo, true, yI, atacandoI, false)),
                    if (poderAtivo)
                      Positioned(left: xJ * c.maxWidth + 90, bottom: 150,
                          child: Container(
                            width: c.maxWidth * .45, height: 36,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [Colors.white, j.corPoder]),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [BoxShadow(color: j.corPoder, blurRadius: 30)],
                            ),
                          )),
                  ])),
            ),
            Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 6, children: [
              IconButton.filled(onPressed: () => setState(() => xJ = (xJ - .06).clamp(.02, .55)),
                  icon: const Icon(Icons.arrow_back)),
              IconButton.filled(onPressed: () => setState(() => xJ = (xJ + .06).clamp(.02, .55)),
                  icon: const Icon(Icons.arrow_forward)),
              FilledButton(onPressed: () { if (yJ == 0) setState(() => vyJ = 26); },
                  child: const Text('⬆️ Pular')),
              FilledButton(onPressed: () => setState(() => agachado = !agachado),
                  child: Text(agachado ? '⬆️ Levantar' : '⬇️ Agachar')),
              FilledButton(onPressed: () => setState(() => defendendo = !defendendo),
                  child: Text(defendendo ? '🛡️ Defendendo' : '🛡️ Defender')),
              FilledButton(onPressed: () => atacar(false), child: const Text('👊 Soco')),
              FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: Colors.deepOrange),
                  onPressed: evoluir, child: const Text('🔥 Evoluir')),
              FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: j.corPoder),
                  onPressed: () => atacar(true), child: Text('⚡ ${j.poder}')),
              if (aguardandoFinal)
                FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: movimentoFinal, child: const Text('💥 FINALIZAR')),
              if (fim && !aguardandoFinal)
                FilledButton(onPressed: () => Navigator.pop(context), child: const Text('↩️ Jogar de novo')),
            ]),
          ]),
        ),
      ),
    );
  }
}
