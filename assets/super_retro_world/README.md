# Super Retro World — primeira versão do interior

**Registro histórico:** esta composição foi substituída pelo pack Modern Tiles
Free. Os arquivos abaixo permanecem arquivados; a decoração atual está descrita
em [Modern Interiors](../modern_interiors/README.md).

Arquivo fornecido pelo usuário:
`/home/fbrandes/Documentos/Assets/SuperRetroWorld_InteriorPack_Full/atlas_48x.png`.
Copiado sem alterações para `interior_48.png` (2304 × 768).
O `STORE.html` incluído no pack aponta para `https://gif-superretroworld.itch.io/`;
não há termos de licença entre os arquivos consultados. Registrar os termos de
uso e atribuição confirmados pela equipe antes da distribuição.

O chão e as paredes usam uma grade nativa de 48 × 48 no Resource
`features/environments/tilesets/interior.tres`. As camadas `Floor` e `Walls`
estão salvas em `features/environments/house_interior.tscn`, editáveis no Godot.
Os móveis usam AtlasTexture na mesma folha, com filtro nearest. A escala é 1×
ou inteira 2×, exceto o tapete decorativo em 1,5×.

| Objeto | Região na folha de 48 px (x, y, largura, altura) |
| --- | --- |
| Mesa de preparo (3 instâncias) | 582, 225, 129, 90 |
| Janela | 681, 24, 75, 45 |
| Quadro | 483, 594, 90, 54 |
| Tapete azul | 792, 168, 96, 96 |
| Pia | 864, 720, 96, 48 |
| Fogão | 1008, 720, 48, 48 |
| Geladeira | 387, 606, 42, 66 |
| Estante | 918, 339, 81, 93 |
| Sofá | 576, 576, 96, 96 |
| Armário | 918, 435, 84, 93 |
| Planta | 771, 654, 42, 66 |
| Porta | 1197, 183, 54, 60 |

Os móveis sólidos têm corpos estáticos em escala 1×, com colisão na base;
tapete, quadro, janela e porta não recebem barreiras extras. A parede sul
tem uma abertura para a saída. O layout mantém spawn e interações existentes,
incluindo os itens de cada fase, a mãe e Tob. A câmera de preview só fica ativa
quando a subcena é executada isoladamente.

A rua e as cutscenes não usam este cenário. A casa base instancia a decoração,
e as fases herdam o interior. A fase 2 usa a janela compartilhada como destino
visual do graveto, substituindo o retângulo e a moldura provisórios.
