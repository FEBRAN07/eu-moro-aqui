# nyknck — poste da rua

Pack local fornecido pelo usuário: `CP_V1.1.0_nyknck`.

| Arquivo no projeto | Origem dentro do pack |
| --- | --- |
| `city_props.png` | `CP_V1.0.4_nyknck/CP_V1.0.4.png` |
| `street_lights.png` | `Animations/SL001.png` |

As folhas foram copiadas sem alteração. O poste curvo foi identificado pela
captura `Captura_de_tela_20261110_170154.png` fornecida pelo usuário. Seu recorte
estático é `(420, 416, 32, 32)` na folha principal. Os pixels visíveis correspondem
ao frame apagado `(32, 416, 32, 32)` da animação.

`features/props/street_lamp.tscn` reúne um `AnimatedSprite2D` e o Resource
`street_lamp_frames.tres`. A animação `idle` exibe o sprite estático nas fases
1, 2, 4 e 5. A fase 3 sobrescreve `animation` e `autoplay` com `storm`,
alternando os frames apagado, fraco `(112, 416, 32, 32)` e aceso
`(64, 416, 48, 32)`. O cone de luz já faz parte da folha, sem luz procedural.

Os frames menores têm margem direita de 16 pixels para manter o canvas comum
de 48 × 32 e impedir deslocamento durante a animação. A escala inteira 8× e
o filtro nearest preservam o pixel art. A base permanece em `(708, 441)` no
mundo; a cena substitui os polígonos antigos, sem adicionar colisões. Os tempos
de cada frame podem ser editados no SpriteFrames pelo Inspector. A modulação
da tempestade e a desativação do ambiente são herdadas normalmente.

O nome do pack identifica nyknck; não há licença ou URL nos arquivos fornecidos.
Confirmar os termos e registrar a atribuição apropriada nos créditos da equipe.
