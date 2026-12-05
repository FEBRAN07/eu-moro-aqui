# Aparências da criança

18 conjuntos autorais fornecidos pela equipe:

- Parados corrigidos (cores da calça): `/home/fbrandes/Downloads/crianças paradas`.
- Caminhada: `/home/fbrandes/Documentos/Assets/anda def`.

Cada subpasta contém `idle.png` e `walk1.png` a `walk5.png`. Os canvas têm
320 × 512. A pasta de origem `negrapreto`
foi associada ao sprite parado `negraPreto.png`; os nomes foram padronizados
no projeto para funcionar também em sistemas que distinguem maiúsculas.

Nos seis sprites parados `pardaLoira`, `pardaPreto`, `pardaRuiva`, `pardoLoiro`,
`pardoPreto` e `pardoRuivo`, a pele foi ajustada no projeto para a paleta dos
quadros de caminhada: cor principal `#7D460E` → `#BC732C` e sombra
`#521E14` → `#895A2A`. A troca preserva os demais pixels, inclusive calça e
transparência. Os arquivos de origem em Downloads não foram modificados.

Cada conjunto tem um `SpriteFrames` editável em
`features/player/appearances/`, com `idle` de um quadro e `walk` de cinco
quadros a 5 fps. `brancoLoiro` é a aparência inicial.

O Autoload `CharacterSelection` mantém a escolha durante a sessão. O seletor
`features/menu/appearance_selector.tscn` faz parte da tela de título e mostra
o sprite parado, com setas e contador. Clique nas setas ou use esquerda/direita
com um dos botões do seletor em foco. Ao trocar de fase ou reiniciar a campanha,
o `EMAPlayer` aplica os frames selecionados. Escala, colisão e movimento continuam
definidos na cena e no script do jogador. A seleção volta ao padrão ao fechar o jogo.

Validação: `godot --headless --path . --script tests/appearance_selection_smoke.gd`.
