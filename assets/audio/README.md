# Trilha e ambiência

Faixas selecionadas pela equipe em `/home/fbrandes/Documentos/audios-ema`,
copiadas para o projeto. A faixa `chuva.mp3` usa o trecho entre 10 e 40,4 segundos
do original: foram removidos os primeiros 10 segundos e o silêncio final para
evitar pausas a cada repetição. O arquivo original na pasta da equipe foi preservado. As outras
duas faixas não foram alteradas. As três faixas de música/ambiência têm repetição
habilitada na importação; os efeitos de escolhas corretas e incorretas tocam uma única vez.

- `ambiente.mp3`: música contínua no menu, créditos, cutscenes e fases 1, 2, 4 e 5.
- `chuva.mp3`: substitui a música na fase 3 inteira, incluindo sua introdução e casa.
- `passaros.mp3`: acompanha a música somente na praça da fase 2; para ao sair,
  reiniciar a fase ou trocar de fase.
- `incorrect_choice.mp3`: cópia do arquivo fornecido
  `~/Downloads/DELTARUNE Chapter 2 WEIRD ROUTE Jingle Sound Effect.mp3`.
  Os primeiros 0,59 segundo de silêncio foram removidos para resposta imediata.
  Substitui o alerta provisório e toca em toda mensagem `Feedback.ERROR`, nas
  cinco fases. Usa o player `IncorrectSound` de `phase_ui.tscn`, bus `SFX`,
  volume −10,48 dB (ganho linear 50% maior que o ajuste anterior de −14 dB)
  e repetição desativada. Mensagens neutras e corretas não o acionam.
- `correct_choice.mp3`: arquivo fornecido
  `~/Downloads/[DELTARUNE] - [Side-BWeird Route Abort Jingle].mp3`, com 0,51 segundo
  de silêncio inicial removido. Toca em `Feedback.SUCCESS`, incluindo coletas
  corretas e conclusões das cinco fases. Usa `CorrectSound` de `phase_ui.tscn`,
  bus `SFX`, volume −12 dB e repetição desativada. O início de um efeito de
  feedback interrompe o efeito oposto; mensagens neutras não acionam nenhum deles.

O Autoload `GameAudio` (`features/audio/game_audio.tscn`) mantém os players entre
cenas. As fases informam `set_phase()` e a fase 2 informa `set_plaza_active()`.
Trocas entre música/chuva e entrada/saída dos pássaros usam fades de 0,8 segundo.
Mudanças entre cenas com a mesma música não reiniciam sua reprodução.

Volumes iniciais: música −16 dB, chuva −10 dB e pássaros −13 dB. Podem ser ajustados
nas propriedades exportadas do nó raiz de `game_audio.tscn`. Os buses `Music` e
`Ambience` ficam em `default_bus_layout.tres`. O áudio funciona também ao executar
fases isoladamente com F6. O efeito de erro e o uivo são independentes da trilha.

Validação: `godot --headless --path . --script tests/audio_smoke.gd`.
