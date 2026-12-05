# Menu de pausa

`pause_menu.tscn` é instanciado na UI compartilhada das cinco fases. O botão
**Menu** fica no cabeçalho do painel lateral, com alvo de toque de 80 × 48.
Esc também abre a pausa quando a UI da fase está disponível; não abre durante
as introduções nem sobre fases desabilitadas pela transição da campanha.

O CanvasLayer da pausa usa camada 40 e `PROCESS_MODE_ALWAYS`. Ao abrir, emite
`opening`, a UI repassa `pause_requested` e o controlador cancela a navegação
do jogador. `SceneTree.paused` congela a gameplay, enquanto os controles da
pausa continuam operando. Um ColorRect preto com alfa 0,5 escurece a renderização
atual; não há captura de tela nem substituição da imagem de fundo.

- **Start:** remove a sobreposição e retoma a árvore existente. A fase, os
  objetos, o inventário e os diálogos continuam carregados. O foco anterior
  é restaurado quando ainda válido.
- **Créditos:** mostra uma instância de `creditos.tscn` em `embedded_mode`.
  O fundo dessa instância fica oculto, o áudio da fase é preservado e seu
  botão Voltar emite `back_requested`, em vez de trocar de cena.
- **Sair:** despausa a árvore e troca para `MenuPrincipal.tscn`. O próximo
  Start da tela de título inicia uma campanha nova.

Os três botões reutilizam os PNGs e o script de realce da tela de título.
Esc volta dos créditos para a pausa; na pausa, retoma o jogo. A saída da árvore
também limpa a pausa para não deixar a tela de título bloqueada.

Os créditos abertos pela tela de título continuam em modo normal, com seu
próprio fundo e retorno à tela de título. Nome e função de cada integrante
continuam centralizados na mesma cena de créditos.

Validação: `godot --headless --path . --script tests/pause_menu_smoke.gd`.
