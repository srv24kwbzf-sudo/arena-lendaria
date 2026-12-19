# Arena Lendária — jogo de luta Flutter (teste)

6 personagens com roupas exóticas e poderes: Kael (Kamehameha), Ryuuto (Hadouken),
Shion (Meteoro de Pégaso), Hiei (Leigan), Sakura (Flor de Cerejeira) e Thorax (Trovão Celestial).

## Como gerar o app do iPhone sem pagar
1. Crie um repositório no GitHub e suba esta pasta inteira.
2. Aba Actions: o workflow "Build iOS IPA" roda num Mac da nuvem e gera o arquivo arena-lendaria-unsigned.ipa (baixe em Artifacts).
3. Instale no iPhone com SideStore ou Sideloadly usando seu Apple ID gratuito.
4. No iPhone: Ajustes > Privacidade e Segurança > Modo de Desenvolvedor (ligar) e
   Ajustes > Geral > VPN e Gerenciamento de Dispositivo > confiar no seu perfil.
5. App grátis expira em 7 dias; SideStore renova sozinho.

## Testar no computador
flutter run (Android/emulador). O código do jogo está em lib/main.dart.
