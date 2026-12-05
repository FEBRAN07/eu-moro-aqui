# Tob caminhando

Sete quadros `Frame10.png` a `Frame16.png`, fornecidos em `~/Downloads/andaTob`,
copiados sem alterações. A animação `walk` de `features/tob/tob_idle.tres` usa
os quadros na ordem numérica, a 7 fps, em repetição.

Os arquivos de caminhada têm canvas de 384 × 512; os anteriores tinham
1024 × 512 com grande margem transparente. AtlasTextures alinham todos a um
canvas lógico de 576 × 512, preservando a posição visível do repouso. Nos novos
quadros, as margens alinham o corpo e os pés; o recorte só remove transparência.

`EMAFollowComponent` aciona `walk` ao se deslocar e retorna a `idle` ao chegar
perto da criança ou ao suspender o acompanhamento. Os quadros de caminhada e
repouso olham originalmente para a direita; o componente espelha os sprites
somente ao se deslocar para a esquerda. Isso vale para a praça da fase 2 e
o acompanhamento até a casa na fase 3. As poses `sad` e `sick` são preservadas.

Validação: `godot --headless --path . --script tests/tob_walk_smoke.gd`.
