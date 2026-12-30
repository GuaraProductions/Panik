# Panik — Jogo de Terror Estilo Slender no Godot 4

> Jogo de terror em primeira pessoa inspirado em *Slender*, criado em livestream na **Godot Engine** com terreno 3D, múltiplos finais, sistema de sustos, filtro CRT/VHS e suporte a controles de desktop e mobile.

**Versão do Godot:** Godot 4.8 (`Mobile` / `Terrain3D 1.1.0`)

![Menu principal do Panik](docs/media/menu.png)

## ⚠️ AVISO IMPORTANTE ⚠️

Este jogo contém **sustos intensos**, **sons altos** e **conteúdo de terror psicológico**.
Não é recomendado para pessoas com problemas cardíacos, sensibilidade a estímulos sonoros ou facilidade para se assustar.

Jogue por sua conta e risco. Fones de ouvido são recomendados para uma experiência imersiva — mas esteja preparado.

## Sobre o projeto

Este projeto nasceu em livestream com o objetivo de construir, do zero, um jogo de terror inspirado em *Slender* na Godot Engine. Você explora uma floresta escura munido apenas de uma lanterna, precisando coletar todas as páginas espalhadas pelo mapa enquanto evita a criatura que o persegue — com múltiplos finais possíveis dependendo das suas ações.

Fique à vontade para usar o código-fonte como referência ou base para os seus próprios projetos.

### Capturas de tela

| Exploração noturna com lanterna | Floresta e terreno 3D (modo dia) |
| --- | --- |
| ![Gameplay noturno](docs/media/gameplay.png) | ![Floresta em modo dia](docs/media/floresta-dia.png) |

## Controles

| Ação | Teclado / Mouse |
| --- | --- |
| Movimentação | `W` `A` `S` `D` |
| Olhar ao redor | Mouse |
| Correr | `Shift` |
| Ligar / desligar lanterna | `F` |
| Pegar página | `E` |
| Pausar / sair | `Esc` |

> O projeto também inclui suporte a joystick virtual para dispositivos móveis via [`addons/virtual_joystick/`](addons/virtual_joystick/) e menu completo de opções (áudio, vídeo e controles) via [`addons/maaacks_options_menus/`](addons/maaacks_options_menus/).

## Estrutura do projeto

- [`project.godot`](project.godot) — configuração do projeto (Godot 4.8, mapeamento de inputs e plugins)
- [`UI/MainMenu/Orquestrador.tscn`](UI/MainMenu/Orquestrador.tscn) ([`Orquestrador.gd`](UI/MainMenu/Orquestrador.gd)) — cena principal que coordena menu inicial, introdução, opções e créditos
- [`UI/MainMenu/MainMenu.tscn`](UI/MainMenu/MainMenu.tscn) — tela inicial com efeito estático e animações de fade
- [`Forest/ForestLevel.tscn`](Forest/ForestLevel.tscn) ([`Forest.gd`](Forest/Forest.gd)) — fase principal da floresta, iluminação dia/noite, spawn de páginas, inimigos e finais
- [`Forest/ForestTerrainData/`](Forest/ForestTerrainData/) — regiões de terreno no formato do **Terrain3D 1.1.0** (`terrain3d_*.res`)
- [`Forest/HUD.gd`](Forest/HUD.gd) e [`Forest/ShaderController.gd`](Forest/ShaderController.gd) — interface do jogador e controle dos shaders de tela
- [`Entities/Player/Player.tscn`](Entities/Player/Player.tscn) — personagem em primeira pessoa com lanterna e estamina
- [`Entities/Enemy/`](Entities/Enemy/) e [`Entities/Decoy/`](Entities/Decoy/) — inimigo perseguidor, inimigos estáticos e iscas (*Jester*)
- [`Entities/Paper/Paper.tscn`](Entities/Paper/Paper.tscn) — páginas coletáveis espalhadas pelo mapa
- [`Shaders/`](Shaders/) — shaders de pós-processamento CRT/VHS, estática e distorção cromática
- [`addons/terrain_3d/`](addons/terrain_3d/) — extensão **Terrain3D 1.1.0**

## Como executar

1. Clone o repositório:
   ```bash
   git clone https://github.com/GuaraProductions/Panik.git
   ```
2. Abra a **Godot 4.8**, clique em **Importar** e selecione [`project.godot`](project.godot).
3. Execute o projeto (`F5`) para iniciar pelo menu principal em [`UI/MainMenu/Orquestrador.tscn`](UI/MainMenu/Orquestrador.tscn), ou rode [`Forest/ForestLevel.tscn`](Forest/ForestLevel.tscn) diretamente (`F6`).

## Licença

Todo o código do jogo está sob a licença MIT (veja [`LICENSE`](LICENSE)), ou seja, fique à vontade para usar da forma que quiser, apenas lembre-se de dar os créditos apropriados.

Essa licença **não** se estende aos assets de terceiros listados abaixo.

## Créditos

### Efeitos sonoros

- Right Grass/Grassy Footstep 4 by Ali_6868 — https://freesound.org/people/Ali_6868/sounds/384869/
- Left Grass/Grassy Footstep 1 by Ali_6868 — https://freesound.org/people/Ali_6868/sounds/384860/
- Left Grass/Grassy Footstep 2 by Ali_6868 — https://freesound.org/people/Ali_6868/sounds/384858/
- one a4 paper sheet grab.wav by shark510 — https://freesound.org/people/shark510/sounds/337812/
- crickets night forest with 2 sharp close cicadas back and forth.flac by kyles — https://freesound.org/people/kyles/sounds/453862/
- Horror Ambience.wav by Zeraora — https://freesound.org/people/Zeraora/sounds/707375/
- estate park Haanwijk NL 112 PM 230206_0555 by klankbeeld — https://freesound.org/people/klankbeeld/sounds/795399/
- interference.aif by electrosnail — https://freesound.org/people/electrosnail/sounds/58929/
- Small_Flashlight_Click_on_01.wav by Rudmer_Rotteveel — https://freesound.org/people/Rudmer_Rotteveel/sounds/457458/
- Clicking VCR power button.mp3 by Pizzazif — https://freesound.org/people/Pizzazif/sounds/639350/

### Texturas

- Monstro feito por "Gordinho"
- Tiny Texture Pack 1 by Screamingbrainstudios — https://screamingbrainstudios.itch.io/tiny-texture-pack

### Modelos

- Car by Quaternius — https://poly.pizza/m/Cz6yDaUcM9
- Metal Fence by Quaternius — https://poly.pizza/m/qWKhREFj7H
- Truck tank by KolosStudios — https://poly.pizza/m/64ayx6pW3O
- Billboard by sirkitree — https://poly.pizza/m/71gPkTkcnHg
- Log Cabin by Poly by Google — https://poly.pizza/m/f7uccD5iyz0
- Tent by Quaternius — https://poly.pizza/m/5Q7qIrfDxA
- Tree by Zsky — https://poly.pizza/m/VfZbAkek1r
- Time Hotel 5.28 (Pad of Paper) — https://poly.pizza/m/7-99AhSn6qj
- Rock by Quaternius — https://poly.pizza/m/RtLRqYjfMs
- Swing Set by Poly by Google — https://poly.pizza/m/e-IJdcqZH4p
- Barrier Single by Quaternius — https://poly.pizza/m/wCUxgt2jSP
- Time Hotel 7.07 by S. Paul Michael — https://poly.pizza/m/8EnRYLQkHLn
- Silo by Quaternius — https://poly.pizza/m/5GhLrv5Ce3
- Slide by Poly by Google — https://poly.pizza/m/dDe3njWPbg0
- Column by Quaternius — https://poly.pizza/m/wLubNpOTX4
- Bonfire by Quaternius — https://poly.pizza/m/Azj9hJwwwG

### Música

- Todas as músicas deste jogo foram geradas com Inteligência Artificial ([Suno.ai](https://suno.com/)).

### Plugins

- Virtual Joystick de Marco Fazio
- `maaacks_options_menus` de Marek
- [Terrain3D](https://github.com/TokisanGames/Terrain3D) de Tokisan Games

### Shaders

- Chromatic Chaos Distortion by CasualGarageCoder
- VHS and CRT monitor effect by pend00
- Chromatic Chaos Distortion (Godot 4) by mrussodev
- Fog shader by Gonkee
- Pixelate by Godot Shaders
