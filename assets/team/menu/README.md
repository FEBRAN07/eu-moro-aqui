# Menu e créditos

Artes fornecidas pela equipe em `~/Downloads/MenuSprites`, copiadas sem alterações.
`Telainicial.png` e `telacredito.png` têm canvas de 1024 × 512;
`start.png`, `credito.png` e `sair.png` são os botões de 262 × 78.
As cenas usam filtro nearest e preservam a proporção dos fundos.

O projeto inicia em `features/menu/MenuPrincipal.tscn`. Iniciar abre a campanha,
Créditos abre a ficha da equipe e Sair fecha o jogo. Setas/Tab e Enter também
operam os botões. Nos créditos, Voltar ao menu ou Esc retorna à tela inicial.
Os nomes e funções ficam no GridContainer `Team` de `features/menu/creditos.tscn`.

O seletor integrado à direita da tela inicial é uma instância de
`features/menu/appearance_selector.tscn`, com moldura, prévia parada e setas.
A escolha é mantida pelo Autoload `CharacterSelection`, sem abrir outra tela.
