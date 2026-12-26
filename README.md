# Friday Night Funkin': VibeCode Engine

Engine de FNF feita em cima da engine oficial (**V-Slice 0.8.7**) da [The Funkin' Crew](https://github.com/FunkinCrew/Funkin).
Os mods da engine oficial continuam usando o mesmo sistema (Polymod) e a mesma versão base.

## O que muda em relação ao jogo oficial

- Título, menu principal e freeplay novos, com o freeplay em lista no estilo da Psych Engine.
- **Options > Preferences:** ghost tapping, botplay, middlescroll, velocidade das notas e da música, opacidade das
  notas do oponente, hit sound, placar detalhado, contador de julgamentos e barra de tempo.
- **Options > Graphics:** shaders, note splashes, hold covers, a opacidade de cada um e o brilho das setas
  do player e do oponente.
- **Options > Mobile:** hitbox em Four Lanes (setas como no PC) ou Arrows, opacidade e modo invisível.

Partidas com Botplay ou velocidade de música diferente de 1x não salvam recorde.

A engine usa seu próprio save e nome de pacote, então pode ficar instalada junto do jogo oficial.
Newgrounds, anúncios e compras do jogo oficial ficam desativados.

- Tema em degradê azul bebê, menus animados e ícone próprio.
- HUD novo: tempo da música centralizado junto das setas, na cor de quem está cantando, contador de julgamentos na vertical e barra de vida com as cores dos personagens.
- Hitbox simples, sem degradê.

## Mods no Android

Na primeira abertura o jogo pede acesso aos arquivos e cria a pasta `.VBEngine` no armazenamento:

- `.VBEngine/mods/`: um mod por pasta.
- `.VBEngine/assets/`: arquivos aqui substituem os do jogo que tiverem o mesmo caminho.

A pasta começa com ponto, então ligue "mostrar arquivos ocultos" no seu gerenciador de arquivos.

## Baixar

Em **Actions > Build VibeCode Engine**, abra a execução mais recente que passou e baixe o arquivo em *Artifacts*
(Windows, Linux ou Android). É preciso estar logado no GitHub.

O APK é assinado com uma chave temporária: para instalar uma versão nova no celular, desinstale a anterior
(isso apaga o save).

## Compilar no seu PC

```
git clone --recurse-submodules https://github.com/SrNikolasGitPort/VibeCode-Engine
```

Depois siga o [guia de compilação](docs/COMPILING.md) a partir do passo 5.

## Créditos e licença

Friday Night Funkin' é de ninjamuffin99, PhantomArcade, Kawai Sprite, evilsk8r e da The Funkin' Crew.
A lista completa está nos créditos do jogo.

O código segue a licença em [LICENSE.md](LICENSE.md). Os assets (submódulos `assets` e `art`) têm licença
própria nos respectivos repositórios e não pertencem à VibeCode Engine.
