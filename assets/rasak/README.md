# Rasak — chão da rua

Sprites fornecidos pelo usuário no pack `Rasaks_Modern_Tileset`, obtido no itch.io.
Origem local: `/home/fbrandes/Documentos/Assets/Rasaks_Modern_Tileset/Tilesets/City/`.

- `city/A5_Street_Rasak.png`: asfalto e sinalização horizontal.
- `city/A2_Modern_City_Rasak.png`: grama da primeira versão, substituída pelo
  pack Farm RPG; permanece arquivada, sem uso no chão atual.

As duas folhas foram copiadas sem alterações. O jogo usa somente arquivos dentro
do projeto. A grade do TileSet é de 48 × 48, com filtro nearest.

O chão é editável em `features/environments/street_ground.tscn`, nas camadas
`Grass`, `Asphalt` e `RoadMarkings`. O atlas do asfalto fica no Resource
`features/environments/tilesets/street.tres`. A grama atual usa um TileSet
separado, documentado em `assets/farm_rpg/README.md`. A cena da rua instancia esse chão;
as fases herdam a rua e preservam suas interações, colisões e efeitos próprios.
Os tiles do chão não bloqueiam o jogador.

O caminho local e os nomes identificam o pack, mas a URL da página, a licença e
os termos de atribuição ainda não foram fornecidos. Registrar essas informações
nos créditos e na documentação de distribuição quando confirmadas pela equipe.
