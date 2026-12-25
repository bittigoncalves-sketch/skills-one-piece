# Baratie — referências B1–B5

Folhas conceituais geradas com a ferramenta nativa de imagens para orientar a modelagem no Blender. Direção visual: blocos voxel legíveis, acabamento cuidado, materiais distintos e fundo neutro. As imagens não são modelos 3D nem validação de integração no jogo.

| Lote | Arquivo | Conteúdo |
|---|---|---|
| B1 | `baratie_quatro_vistas.png` | Restaurante-navio, cabeça de peixe na proa, deques, frente/lado/costas/topo. |
| B2 | `salao_baratie_planta_vistas.png` | Salão, mesas, balcão, planta e vistas de corte. |
| B2 | `cozinha_baratie_planta_vistas.png` | Cozinha, equipamentos, planta e vistas de corte. |
| B3 | `plataformas_baratie_abertas.png` | Plataformas laterais abertas para combate, vistas e planta. |
| B4 | `galeao_don_krieg_destruido.png` | Galeão danificado, velas rasgadas, casco rompido e vistas. |
| B5 | `zeff_tres_vistas.png` | Zeff, chapéu de cozinheiro, bigode e perna de madeira. |
| B5 | `sanji_tres_vistas.png` | Sanji de terno e cabelo loiro. |
| B5 | `don_krieg_tres_vistas.png` | Don Krieg com armadura dourada e capa. |
| B5 | `gin_tres_vistas.png` | Gin e suas armas com pesos. |
| B5 | `pearl_tres_vistas.png` | Pearl com armadura e escudos circulares. |

## Observações para modelagem

- Réguas são ilustrativas e não definem escala de produção. Em especial, a de Zeff chega a 4 m incluindo o chapéu; ajustar dimensões de personagens ao rig e à câmera reais do jogo.
- B3 foi gerada separadamente e redesenha o casco, as cores e a superestrutura de B1. Usar B1 como referência do restaurante e B3 para a disposição das plataformas; adaptar formato, pontos de fixação, acesso e altura ao casco escolhido. Os pisos aparecem poligonais, portanto sua silhueta de nadadeira deve ser resolvida no modelo.
- Salão e cozinha foram gerados em folhas independentes: compatibilizar dimensões, portas, janelas, circulação e ligação entre ambientes com B1 antes de construir. As plantas e vistas não são medidas técnicas verificadas.
- No galeão, conciliar danos, mastros e aberturas entre as vistas e decidir como sua silhueta será usada na cena.
- Os personagens são propostas visuais; adequar roupas, proporções e acessórios aos personagens reais do jogo. A maça e o escudo separados na folha de Krieg são acessórios conceituais gerados, não equipamento obrigatório.

## Conjunto de prompts

Direção comum: conceito para jogo voxel de blocos, formas legíveis, acabamento cuidadoso, fundo neutro, vistas alinhadas e régua em metros; somente rótulos de vista, sem copiar quadros do anime.

1. Restaurante-navio Baratie com grande cabeça de peixe na proa, casco, deques, salão em vários níveis e nadadeiras; frente, lado, costas e topo.
2. Salão náutico com mesas, cadeiras, balcão e circulação; cozinha com fogão, coifa, bancadas, pia e prateleiras. Uma folha por ambiente, com planta e vista interna.
3. Plataformas laterais abertas e conectadas ao navio, com piso utilizável para combate; planta, frente e lado.
4. Galeão de Don Krieg seriamente danificado, com madeira quebrada, velas rasgadas, mastros e partes internas expostas; três vistas.
5. Uma folha por personagem, frente/lado/costas: Zeff com chapéu e perna de madeira; Sanji de terno; Don Krieg em armadura dourada; Gin com armas de peso; Pearl com escudos e armadura.
