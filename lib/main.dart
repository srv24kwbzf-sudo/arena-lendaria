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
  Personagem('Kuro-Maru', 'Corte Ferrugem', 'Poncho amarelo rasgado, wakizashi serrilhada', 'assets/kuro.png', Color(0xFF8A6D2F), Colors.orangeAccent, 26),
  Personagem('Zahara', 'Lâmina das Dunas', 'Duelista nômade, cimitarra', 'assets/zahara.png', Color(0xFFB08954), Colors.amberAccent, 24),
  Personagem('Bran', 'Coração de Latão', 'Armadura de latão, espada grande', 'assets/bran.png', Color(0xFF7A5A2E), Colors.yellowAccent, 28),
  Personagem('Soraia', 'Neon Duplo', 'Máscara branca, duas lâminas neon', 'assets/soraia.png', Color(0xFF20313A), Colors.cyanAccent, 25),
  Personagem('Oakhaven', 'Corrente Viva', 'Gladiador, espada-chicote segmentada', 'assets/oakhaven.png', Color(0xFF6E4A2F), Colors.deepOrangeAccent, 27),
  Personagem('Tarek', 'Vento Verde', 'Dao de Jade, chapéu de palha', 'assets/tarek.png', Color(0xFF2E5A3A), Colors.greenAccent, 24),
];

// Golpes compatíveis do guia KOF 2002 adaptados a cada lutador
const golpesKof = {
  'Kuro-Maru': ['Yami Barai', 'Oniyaki', 'Aoi Hana x3', 'Ya Otome'],
  'Zahara': ['Diamond Breath', 'Crow Bite', 'Ray Spin', 'Diamond Edge'],
  'Bran': ['Power Wave', 'Burn Knuckle', 'Rising Tackle', 'Power Geyser'],
  'Soraia': ['San Ren Geki', 'Hishou Kyaku', 'Hi En Zan', 'Houou Kyaku'],
  'Oakhaven': ['Upper Duel', 'Sledgehammer', 'Jet Counter', 'Final Impact'],
  'Tarek': ["Ko'ou Ken", 'Hien Shippuu Kyaku', 'Haoh Shikou Ken', 'Ryuuko Ranbu'],
};

const cenarios = ['assets/stage1.jpg','assets/stage2.jpg','assets/stage3.jpg','assets/stage4.jpg','assets/stage5.jpg','assets/stage6.jpg'];
const nomesCenarios = ['Subsolo de Ferro','Beco Neon','Mercado Coberto','Porto do Rio','Pátio de Contêineres','Beco do Viaduto'];

class LutaApp extends StatelessWidget {
  const LutaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Arena Lendária',
        theme: ThemeData.dark(useMaterial3: true),
        home: const Menu(),
      );
}


class Menu extends StatelessWidget {
  const Menu({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Color(0xFF1A1026), Color(0xFF3A1F14), Color(0xFF000000)]),
          ),
          child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Image.asset('assets/select.jpg', height: 190, fit: BoxFit.cover),
            const Text('COPA DO FERRO E NEON', textAlign: TextAlign.center,
                style: TextStyle(fontSize: 52, fontWeight: FontWeight.w900, color: Colors.amber, height: 1.05)),
            const SizedBox(height: 10),
            const Text('Kuro-Maru • Zahara • Bran • Soraia • Oakhaven',
                style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 36),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red, padding: const EdgeInsets.symmetric(horizontal: 44, vertical: 18)),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const Selecao())),
              child: const Text('🥊 JOGAR', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 14),
            const Text('Rounds de 80 segundos • Vença 2 rounds • Finalize ele!',
                style: TextStyle(color: Colors.white54)),
          ])),
        ),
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
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Luta(jogador: p))),
              child: Container(
                decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(18)),
                child: Column(children: [
                  Expanded(child: Image.asset(p.foto, fit: BoxFit.cover, width: double.infinity)),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(children: [
                      Text(p.nome, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      Text(p.roupa, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11)),
                      Text((golpesKof[p.nome] ?? []).join(' • '), textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: Colors.amber)),
                      const SizedBox(height: 4),
                      FilledButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Luta(jogador: p))), child: Text('🥊 LUTAR com ${p.nome}')),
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
  late int cenario;
  int hpJ = 100, hpI = 100, energia = 0, energiaI = 0, evolucao = 0, combo = 0, hitstop = 0, pausa = 0;
  int round = 1, vJ = 0, vI = 0, tempo = 80;
  double xJ = .16, xI = .72, yJ = 0, yI = 0, vyJ = 0;
  bool poderAtivo = false, fim = false, aguardandoFinal = false;
  bool defendendo = false, agachado = false, atacandoJ = false, atacandoI = false, defendendoI = false;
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
    cenario = Random().nextInt(cenarios.length);
    loop = Timer.periodic(const Duration(milliseconds: 33), (_) {
      if (!mounted) return;
      if (hitstop > 0) { hitstop--; return; }
      if (pausa > 0) { pausa--; if (pausa == 0 && !fim) setState(() => msg = '🏁 Round $round — LUTE!'); return; }
      if (fim) return;
      tick++;
      if (tick % 30 == 0 && tempo > 0) tempo--;
      if (tempo == 0 && !fim) { hpI = hpJ > hpI ? 0 : hpI; hpJ = hpJ <= hpI ? 0 : hpJ; checarFim(); }
      setState(() {
        if (flashI > 0) flashI--; if (flashJ > 0) flashJ--;
        if (yJ > 0 || vyJ > 0) { yJ += vyJ; vyJ -= 6; if (yJ <= 0) { yJ = 0; vyJ = 0; } }
        final dist = (xI - xJ).abs();
        if (tick % 16 == 0) {
          final r = Random().nextInt(12);
          defendendoI = r == 9 && dist < .45;
          if (dist > .34) xI = (xI - .055).clamp(.40, .88);
          else if (r < 2) xI = (xI + .05).clamp(.40, .88);
          if (r == 10 && yI == 0) yI = 80;
          if (energiaI >= 50 && dist < .6) {
            energiaI -= 50; atacandoI = true; golpeI = 3; flashJ = 7; hitstop = 4;
            hpJ = max(0, hpJ - (defendendo ? 3 : inimigo.danoPoder));
            xJ = (xJ - .07).clamp(.02, .55);
            msg = '${(golpesKof[inimigo.nome] ?? [inimigo.poder])[1].toUpperCase()}!!!';
            Timer(const Duration(milliseconds: 320), () { if (mounted) setState(() { atacandoI = false; golpeI = 0; }); });
            checarFim();
          } else if (r < 6 && dist < .45) {
            atacandoI = true; golpeI = 1 + Random().nextInt(2); flashJ = 6; hitstop = 3;
            Timer(const Duration(milliseconds: 280), () { if (mounted) setState(() { atacandoI = false; golpeI = 0; }); });
            hpJ = max(0, hpJ - (defendendo ? 1 : (4 + Random().nextInt(7))));
            if (!defendendo) xJ = (xJ - .035).clamp(.02, .55);
            msg = defendendo ? '🛡️ Defendeu!' : '${inimigo.nome} atacou!';
            energia = min(100, energia + 10); energiaI = min(100, energiaI + 12);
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
      if (vJ >= 2) { aguardandoFinal = true; msg = '💥 K.O.! ⚔️ FINALIZE ELE!'; }
      else msg = '💀 Você perdeu a luta';
    } else {
      msg = hpI <= 0 ? '💥 K.O.! Você venceu o round!' : '💥 K.O.! ${inimigo.nome} venceu o round!';
      round++; hpJ = 100; hpI = 100; energia = 0; energiaI = 0; combo = 0; tempo = 80; xJ = .16; xI = .72;
      pausa = 55;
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
      atacandoJ = true; golpeJ = especial ? 3 : (combo % 2 == 0 ? 1 : 2); flashI = 6; hitstop = especial ? 5 : 3;
      Timer(const Duration(milliseconds: 280), () { if (mounted) setState(() { atacandoJ = false; golpeJ = 0; }); });
      final dist = (xI - xJ).abs();
      if (especial) {
        energia -= 50; poderAtivo = true;
        hpI = max(0, hpI - (defendendoI ? 4 : widget.jogador.danoPoder + evolucao * 12));
        xI = (xI + .07).clamp(.40, .88);
        msg = '${(golpesKof[widget.jogador.nome] ?? [widget.jogador.poder])[min(evolucao + 1, 3)].toUpperCase()}!!!';
        Timer(const Duration(milliseconds: 700), () { if (mounted) setState(() => poderAtivo = false); });
      } else if (dist > .45) {
        msg = 'Longe demais! Aproxime-se 👉';
      } else {
        hpI = max(0, hpI - (defendendoI ? 1 : (5 + Random().nextInt(8)) + (agachado ? 3 : 0)));
        if (!defendendoI) xI = (xI + .035).clamp(.40, .88);
        energia = min(100, energia + 15); energiaI = min(100, energiaI + 8);
        combo++;
        msg = defendendoI ? '${inimigo.nome} defendeu!' : combo >= 3 ? 'COMBO x$combo!' : (agachado ? 'Rasteira!' : 'Golpe certeiro!');
        if (combo >= 3) hpI = max(0, hpI - 6);
      }
      checarFim();
    });
  }

  void movimentoFinal() {
    if (!aguardandoFinal) return;
    setState(() {
      aguardandoFinal = false; poderAtivo = true;
      msg = '💥 ${(golpesKof[widget.jogador.nome] ?? [widget.jogador.poder]).last.toUpperCase()} — FINALIZAÇÃO!!! 🏆 VOCÊ VENCEU!';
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
          child: Transform(
                alignment: Alignment.bottomCenter,
                transform: Matrix4.identity()..scale(espelhado ? -1.0 : 1.0, escalaY),
                child: ColorFiltered(
                  colorFilter: ColorFilter.mode(
                      flash > 0 ? Colors.white.withOpacity(.55) : Colors.transparent,
                      BlendMode.srcATop),
                  child: Image.asset(p.foto, width: 170, height: 260, fit: BoxFit.contain),
                ),
              ),
        ),
        Container(width: 90, height: 14,
            decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(50))),
        if (golpe > 0)
          Text(golpe == 1 ? '⚔️💥' : golpe == 2 ? '🦵💨' : '⚡💥✨',
              style: const TextStyle(fontSize: 26)),
        Text(p.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final j = widget.jogador;
    return Scaffold(
      appBar: AppBar(title: Text('${j.nome} vs ${inimigo.nome} — ${nomesCenarios[cenario]}')),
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
            barra('Energia ${inimigo.nome}', energiaI, Colors.purpleAccent),
            Text('⏱️ $tempo s  •  Round $round  •  Vitórias: você $vJ x $vI ${inimigo.nome}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(msg, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            Expanded(
              child: LayoutBuilder(builder: (_, c) => Stack(children: [
                    Positioned.fill(child: Image.asset(cenarios[cenario], fit: BoxFit.cover)),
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
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              GestureDetector(
                onPanUpdate: (d) => setState(() {
                  xJ = (xJ + d.delta.dx / 700).clamp(.02, .55);
                  if (d.delta.dy < -6 && yJ == 0) vyJ = 26;
                  agachado = d.delta.dy > 6;
                }),
                onPanEnd: (_) => setState(() => agachado = false),
                child: Container(
                  width: 116, height: 116,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white10,
                      border: Border.all(color: Colors.amber, width: 2)),
                  child: const Center(child: Text('🕹️', style: TextStyle(fontSize: 54))),
                ),
              ),
              const Text('Joystick\narraste ← →\n↑ pular ↓ agachar',
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 12)),
              Column(children: [
                FilledButton(onPressed: () => atacar(false), child: const Text('👊 Soco')),
                const SizedBox(height: 6),
                FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: j.corPoder),
                    onPressed: () => atacar(true), child: Text('⚡ ${j.poder}')),
              ]),
            ]),
            const SizedBox(height: 8),
            Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 6, children: [
              FilledButton(onPressed: () => setState(() => defendendo = !defendendo),
                  child: Text(defendendo ? '🛡️ Defendendo' : '🛡️ Defender')),
              FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: Colors.deepOrange),
                  onPressed: evoluir, child: const Text('🔥 Evoluir')),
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
