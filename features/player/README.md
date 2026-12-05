# Movimento por toque

As cinco fases usam a mesma cena `player.tscn`. Toque no chão para indicar o
destino; a criança caminha até ele. Arrastar o dedo atualiza o destino. Um
círculo dourado marca o ponto pretendido. A interação continua explícita pelo
botão **Interagir**, evitando que um toque de movimento conte como escolha.

## Responsabilidades

- `player_input.gd`: recebe `InputEventScreenTouch`/`ScreenDrag` apenas depois
  da GUI (`_unhandled_input`). Ignora cliques emulados pelo Android no gameplay;
  essa emulação continua habilitada para os botões nativos de menus e diálogos.
- `player.gd`: converte a posição do toque pelo transform da câmera, aplica
  velocidade e `move_and_slide`, mantém as animações e os limites do ambiente.
  Teclado assume o controle ao ser usado. Desabilitar o jogador, trocar de área,
  perder foco ou cancelar um toque elimina o caminho pendente.
- `touch_navigation.gd`: testa primeiro um caminho direto com o corpo do jogador.
  Se bloqueado, calcula uma rota em `AStarGrid2D` com células de 24 pixels,
  usando a colisão real de `Feet`. O grid é armazenado até mudar de ambiente.
  A rota é suavizada com testes de movimento para manter distância dos obstáculos;
  destinos bloqueados são aproximados por pontos livres e alcançáveis.
- `phase_ui.gd`: mostra instruções de toque e um botão de interação de 64 pixels
  de altura, dourado com texto escuro quando disponível e discreto quando inativo.
  Os controladores de fase conectam esse pedido ao jogador e enviam
  a indicação de ação próxima. A UI não decide resultados ou recompensas.

As fases continuam responsáveis por suas escolhas. O controle não coleta itens
nem aciona portas automaticamente ao chegar ao destino. As alterações de
`walk_bounds` invalidam o cache e o caminho; o grid só é consultado na física,
depois da ativação dos corpos do cenário. Caminhos que deixam de avançar são
cancelados, evitando que o personagem fique andando contra uma parede.

O HUD reconhece dispositivos móveis/touchscreen e também habilita o modo ao
receber um toque. `PhaseUI.force_touch_controls` permite inspecioná-lo no editor.
O jogo mantém o formato horizontal. Diálogos e escolhas usam os botões nativos;
toques no HUD são consumidos pela GUI e não chegam ao movimento.

## Verificação

```sh
godot --headless --path . --script tests/touch_navigation_smoke.gd
godot --headless --path . --script tests/touch_ui_smoke.gd
```

Os testes simulam toque e emulação de mouse, verificam desvios de colisão,
alcance das interações nos ambientes das cinco fases, transformação da câmera,
cancelamento durante diálogos, retorno ao teclado e layouts horizontais de
celular/tablet. A validação em um dispositivo Android físico ainda é necessária
para avaliar a sensação de toque, desempenho e tamanho dos controles.
