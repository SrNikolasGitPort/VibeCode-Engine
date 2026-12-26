# Friday Night Funkin': VibeCode Engine

Engine de FNF feita em cima da engine oficial (**V-Slice 0.8.7**) da [The Funkin' Crew](https://github.com/FunkinCrew/Funkin).
Os mods da engine oficial continuam usando o mesmo sistema (Polymod) e a mesma versão base.

## O que a VibeCode adiciona

Tudo fica em **Options > VibeCode**:

| Opção | O que faz | Padrão |
|---|---|---|
| Ghost Tapping | Apertar sem nota: nunca pune, só entre turnos, ou sempre pune | Off (PC), Between Turns (celular) |
| Botplay | O jogo toca sozinho | Desligado |
| Middlescroll | Suas notas no meio da tela | Desligado |
| Note Splashes | Efeitos ao acertar notas | Ligado |
| Opponent Notes Opacity | Transparência das notas do oponente | 100% |
| Hit Sound Volume | Som ao acertar notas | 0% |
| Scroll Speed | Multiplica a velocidade das notas | 1x |
| Song Speed | Velocidade da música | 1x |
| Detailed Score | Erros, precisão e classificação (SFC, GFC, SDCB, Clear) | Ligado |
| Judgement Counter | Contador de Sick, Good, Bad, Shit e Miss | Desligado |
| Song Time Bar | Barra com o tempo da música | Ligado |

Partidas com Botplay ou Song Speed diferente de 1x não salvam recorde.

A engine usa seu próprio save e nome de pacote, então pode ficar instalada junto do jogo oficial.
Newgrounds, anúncios e compras do jogo oficial ficam desativados.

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
