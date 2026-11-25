# Pixel 16 Woods — bordas da praça

Arquivo fornecido pelo usuário:
`/home/fbrandes/Documentos/Assets/pixel_16_woods v2 free/free_pixel_16_woods.png`.
Copiado sem alterações para `free_pixel_16_woods.png` (352 × 192 pixels).
Autor, URL e termos de licença não acompanham o arquivo local consultado;
registrar os dados confirmados pela equipe antes da distribuição.

Recortes usados em `features/phase_two/plaza_scenery.tscn`:

| Elemento | Região (x, y, largura, altura) |
| --- | --- |
| Árvore grande | 275, 10, 59, 70 |
| Árvore pequena | 275, 92, 28, 36 |
| Pinheiro | 308, 97, 25, 31 |
| Pedra | 224, 36, 16, 12 |
| Flores amarelas | 81, 87, 14, 7 |
| Flores rosadas | 97, 87, 14, 7 |

Todos usam escala inteira 3× e filtro nearest. Os nós de `BorderDecor` ficam
ancorados na base do objeto para facilitar o posicionamento. Árvores possuem
colisão pequena no tronco, em escala 1×; pedras e flores são decoração.
Os objetos ficam nas margens, preservando a região central e o caminho dos
três pontos da brincadeira. Algumas copas ultrapassam a borda do mapa para
formar uma moldura de vegetação.
