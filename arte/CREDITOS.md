# Créditos

Todos os materiais de terceiros são **CC0 1.0** (domínio público): uso livre, sem obrigação de crédito. Ficam registrados aqui por respeito e para referência.

| Material | Autor | Onde aparece |
| --- | --- | --- |
| Concrete Floor Worn 001, Floor Tiles 06, Concrete Wall 003, Stone Brick Wall 001, Weathered Brown Planks, Fabric Leather 01 | Poly Haven (polyhaven.com) | Textura de pedra, piso, madeira e tecido na sala, na capa e na interface |
| Paper003, Cardboard004 | ambientCG (ambientcg.com) | Folhas de papel e etiquetas |
| Particle Pack: smoke, star, slash, scorch | Kenney (kenney.nl) | Poeira, impacto, vassourada e queimado no chão |
| Splat Pack | Kenney (kenney.nl) | Musgo e umidade no piso |

Obtidos no pacote npm `@nice2dev/assets-2d` 1.2.0, que registra origem e licença de cada arquivo.

Fontes: Titan One e Rubik, licença SIL Open Font (em `fontes/`).

O resto foi desenhado para este jogo: salas, andares, objetos, porta, personagens, letreiro, ícones e interface. Os programas que pintaram a arte estão em `como_foi_feita/`. Para refazer:

```
npm pack @nice2dev/assets-2d@1.2.0    (e extrair)
pip install numpy opencv-python cairocffi
TEXTURAS=<pasta extraída>/package/files/  SAIDA=saida  python sala.py    (depois menu.py, ui.py, fase3.py, personagens.py, pecas.py, quarto.py, andares.py, objetos.py e ronda.py)
```

As fontes Titan One e Rubik precisam estar instaladas no sistema.

## Som e música

- **Música:** composta para este jogo. As partituras estão em `como_foi_feita/musica.py`, tocadas com o banco de instrumentos **GeneralUser GS 2.0.3**, de S. Christian Collins, de uso livre para fazer música.
- **Efeitos:** montados em camadas por `como_foi_feita/sons.py`, com gravações **CC0** de Kenney (kenney.nl) e de colaboradores do OpenGameArt e do Freesound, reunidas no pacote npm `game-sound-effects` 0.2.6.
