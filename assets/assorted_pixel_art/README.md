# Assorted Pixel Art — detalhes da grama

Arquivo fornecido pelo usuário:
`/home/fbrandes/Documentos/Assets/AssortedPixelArt/TopDownModernExterior_16x16.png`.
Copiado sem alterações para `top_down_modern_exterior.png`.

O TileSet `features/environments/tilesets/grass_details.tres` usa três recortes
de 16 × 16: `(5, 6)` tufo, `(5, 7)` flores e `(3, 5)` terra. A camada
`GrassDetails` de `street_ground.tscn` tem escala 3× e filtro nearest, com
13 detalhes distribuídos na grama e sem colisões. As cinco ruas herdam a camada;
asfalto, grama-base e sinalização permanecem iguais.

Os recortes têm fundo verde opaco RGB `(78, 119, 28)`. O shader
`grass_details.gdshader` oculta somente essa cor para revelar a grama-base,
preservando os PNGs originais. O material fica restrito à camada de detalhes;
a modulação da tempestade continua sendo herdada do cenário.

Autor, URL de origem e licença não acompanham o arquivo local. Registrar os
dados confirmados pela equipe nos créditos e na documentação de distribuição.

## Chão da praça

O TileSet `features/environments/tilesets/plaza.tres` usa a mesma folha, com
grade nativa de 16 × 16. As camadas da praça têm escala 3× para formar células
de 48 pixels no mundo. Grama usa `(1, 6)`; folhas/tufos e flores usam `(5, 6)`
e `(5, 7)`. A areia usa as nove células entre `(6, 5)` e `(8, 7)`, incluindo
o preenchimento `(7, 6)` e as bordas de transição para grama.

O terreno **Caminho de areia** permite pintar os trechos e suas bordas no editor.
As células estão persistidas em `features/phase_two/plaza_scenery.tscn`, nas
camadas `Grass`, `SandPath` e `GrassDetails`. Nesta cena o verde de fundo dos
detalhes coincide com a grama-base, dispensando o shader usado na rua.
