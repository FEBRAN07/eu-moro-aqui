# Cozy Town — exterior da casa

Arquivo fornecido pelo usuário em
`/home/fbrandes/Documentos/Assets/town free/free version.png`, copiado sem
alterações para `free_version.png`. O `read me.txt` do pack identifica a folha
como versão gratuita de **Cozy Town**, sem informar termos de licença ou autor.

A cena reutilizável `features/props/house_exterior.tscn` usa um AtlasTexture
com região `(0, 0, 96, 96)`, contendo a casa completa no canto esquerdo da folha.
O Sprite2D usa escala inteira 4× e filtro nearest, sem deformar a imagem.
Portas e janelas já fazem parte da arte; os polígonos provisórios foram removidos.

A rua base instancia a casa em `Scenery/HouseBuilding`, na posição `(129, -10)`.
A porta visual fica alinhada à interação existente em `(317, 346)`, preservando
o fluxo para o interior. As cinco fases herdam a alteração, inclusive a modulação
de chuva. A decoração do interior permanece independente.

Os corpos estáticos `Facade` e `Roof` têm contornos próprios aproximados da
silhueta da arte. A escala da física permanece 1×; os vértices já estão nas
dimensões de mundo do visual ampliado. Ao substituir o sprite ou alterar suas
proporções, conferir os dois polígonos e a posição da interação da porta.

URL de origem, autor e condições de atribuição/distribuição ainda precisam ser
registrados a partir dos termos confirmados pela equipe.

## Fonte da praça

`features/props/fountain.tscn` recorta a fonte em `(133, 4, 38, 28)`, na mesma
folha, com escala 3× e filtro nearest. A praça instancia a fonte em `(444, 396)`,
entre os trechos do percurso. Um corpo estático com polígono na base impede
o jogador de atravessar a bacia, sem bloquear o caminho da brincadeira.
