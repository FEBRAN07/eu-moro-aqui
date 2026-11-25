# Modern Tiles Free — interior atual da casa

Origem fornecida pelo usuário:
`/home/fbrandes/Documentos/Assets/Modern tiles_Free/Interiors_free/48x48/`.

- `Interiors_free_48x48.png` → `furniture_48.png` (768 × 4272).
- `Room_Builder_free_48x48.png` → `room_builder_48.png` (816 × 1104).
- `LICENSE.txt` foi copiado do diretório principal do pack. A licença fornecida
  permite projetos não comerciais e proíbe uso comercial e revenda das alterações.

Os PNGs permanecem intactos. A composição se inspira nas artes `salaTapete.png`
e `cozinha.png` da equipe, em `Sprites EMA/Cenários `: sofá/tapete verdes,
paredes amarelas, piso de madeira e cozinha à direita. Não é uma transposição
pixel a pixel das ilustrações laterais para a perspectiva superior da gameplay.

`features/environments/house_interior.tscn` contém as camadas editáveis `Floor`
e `Walls` e os móveis separados. O atlas de piso/parede está em
`features/environments/tilesets/interior.tres`, na grade nativa de 48 pixels.
A madeira usa as células `(4, 13)` e `(5, 13)`; o piso claro da cozinha usa
`(11, 7)`, `(12, 7)`, `(11, 8)`, `(12, 8)`; a parede usa `(1, 7)` e `(1, 8)`.

| Móvel | Recorte em `furniture_48.png` (x, y, largura, altura) |
| --- | --- |
| Sofá | 48, 3474, 144, 84 |
| Tapete | 540, 858, 72, 54 |
| Janela | 345, 1173, 75, 60 |
| Planta | 501, 2139, 54, 93 |
| Bancadas | 0 / 48 / 96, 2736, 48, 96 |
| Fogão a lenha | 576, 3888, 96, 120 |
| Armário alto | 576, 1920, 48, 96 |
| Armário de parede | 537, 2331, 81, 96 |
| Porta | 528, 1161, 96, 84 |

O sofá recebe uma modulação verde no Sprite2D, sem editar a folha. Escalas e
colisões ficam separadas; os corpos estáticos permanecem em escala 1×. O piso
da cozinha começa em x=480, e a sala ocupa o canto superior esquerdo. O corredor
central leva à saída em `(408, 552)`. O sprite da porta fica em `(408, 582)`, com
a base em y=624, alinhada à parede sul. O círculo provisório foi ocultado e o
título da saída fica acima da porta. O filtro nearest é herdado pela decoração.

A parede sul tem preenchimento contínuo atrás do sprite, cobrindo os cantos
transparentes e eliminando frestas laterais. A passagem física vai de x=360
a x=456, acompanhando os 96 pixels de largura da porta; o fundo visual não
adiciona colisão no vão.

O interior usa `camera_frame = Rect2(24, 96, 816, 544)`, também no preview da
decoração, para ocupar mais espaço na tela. As fases aplicam o enquadramento
do ambiente durante a transição. Os limites horizontais do jogador terminam
em x=780 para manter seus rótulos dentro da área de gameplay ampliada.

As interações de restos de comida, ração e água ficam na cozinha, respectivamente
em `(528, 300)`, `(624, 300)` e `(752, 300)`. O pano/caminha ficam em `(240, 410)`,
à frente da sala, e Tob acolhido aparece no tapete em `(234, 348)`.
Os identificadores e as regras das fases foram preservados. A fase 2 continua
usando a janela compartilhada como destino do graveto.

Os ícones de restos, ração e água foram reduzidos em 25% em relação ao cenário:
suas escalas são, respectivamente, 1,5×, 1,125× e 2,25×. O tamanho dos nós de
interação e os seus raios não foram reduzidos.

A primeira decoração com Super Retro World foi substituída; seus arquivos e
registro de origem continuam arquivados, sem referências no interior atual.
