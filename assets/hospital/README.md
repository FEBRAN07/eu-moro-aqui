# Hospital — cenário da clínica veterinária

Origem fornecida pelo usuário: `/home/fbrandes/Documentos/Assets/tilesetHospital/`.

- `tilesethospital-4.png` foi copiado intacto para `hospital_tiles.png` (512 × 512).
- `Sprite-0007.png` foi consultado como referência de composição: quarto clínico,
  equipamentos, escritório com mesa e computador, plantas e janelas.
- `LICENSE.txt` foi extraído do arquivo `license.zip`, sem os metadados de macOS.
  A licença fornecida permite uso comercial e não comercial, não permite revender
  ou redistribuir o asset e torna os créditos opcionais. Consulte o texto completo.

A cena `features/phase_four/clinic_scenery.tscn` substitui o cenário provisório.
`Floor` e `Walls` são TileMapLayer editáveis, com tiles nativos de 16 × 16 e
escala 3×, formando células de 48 pixels. O piso da consulta é verde, usando
a célula `(13, 20)` do exemplo fornecido, e o canto
do escritório usa madeira. O TileSet fica em `features/environments/tilesets/clinic.tres`.

| Objeto | Região (x, y, largura, altura) |
| --- | --- |
| Maca / mesa de exame | 320, 32, 32, 64 |
| Mesa do veterinário | 424, 104, 48, 24 |
| Computador | 264, 202, 16, 22 |
| Cadeira do escritório | 454, 33, 20, 31 |
| Armário de medicamentos | 256, 32, 32, 64 |
| Armário com balança | 227, 42, 26, 51 |
| Carrinho médico | 354, 47, 28, 49 |
| Suporte de soro | 391, 40, 15, 53 |
| Banco de espera | 265, 239, 46, 17 |
| Planta | 385, 197, 22, 27 |
| Flores | 360, 209, 15, 15 |
| Janelas | 32 / 64 / 96, 96, 32, 32 |
| Símbolo circular da parede | 326, 102, 20, 21 |
| Cartaz médico | 423, 226, 18, 28 |
| Porta | 198, 134, 20, 26 |

A maca fica em `(440, 360)`, perto do centro da sala, com Tob em `(440, 350)`.
A mesa do veterinário fica em `(680, 226)`, no canto superior direito. As
interações com o veterinário, a mãe e a saída mantêm suas posições e regras.
O mobiliário sólido possui colisões próprias em escala 1×, independentes da
escala visual de 2× ou 3×. Plantas e armários também têm colisão na base;
elementos de parede e porta são decorativos. Todos usam filtro nearest.

A consulta continua representada pelas regras educativas da fase 4; o cenário
e os equipamentos não acrescentam administração de medicamentos nem novos procedimentos.
