# Resultado esperado do leitor (regressão)

Rodar todos os PDFs de `testes/pdfs/` depois de qualquer mudança no leitor. Nada aqui pode piorar.
(Leitor de 2026-11-29k: regras de gancho/transpasse configuráveis em Regras e preços; com os valores padrão, mesmos resultados.)

Os PDFs têm nomes neutros (o repositório é público): não usar nomes de clientes aqui.

## pilares-blocos-sem-tabela.pdf — prancha sem tabela (leitor de chamadas)
- 10 posições em 4 elementos · 874 peças · ~320 kg de corte · cartão "Conferir" (sem tabela)
- BLOCO ×9: N1 ø8 Estribo 46×46 qtd 45 C=196; N2 ø8 Estribo 63×36 qtd 18 C=210 (em X · cinta N1 · confere)
- P1…P23 ×21: N4 ø10 Reta 288 qtd 84; N1 ø5 Estribo 10×26 qtd 609 C=83
- P24 / P26: N5 ø12,5 Reta 288 qtd 6; N2 ø5 Estribo 10×36 qtd 24 / 29 C=103;
  N3 ø5 **Grampo S** A=10, corte 20 (C proj. 24 → 20), qtd 24 / 29
- Etapas: Blocos, Pilares

## fundacao-tqs-7-folhas.pdf — TQS com 7 folhas (estacas, blocos, baldrames, pilares, piscina)
- 178 posições em 61 elementos · 2.980 peças · 1.372,5 kg de corte · cartão "Confere"
- Conferência por bitola, todas "confere": ø5 1.724,4 m · ø6,3 337,7 m · ø8 201,9 m · ø10 1.512,5 m · ø12,5 11,8 m
- Etapas: Estacas 4 pos. ~456 kg · Blocos 9 · Vigas baldrames 116 · Pilares 33 · Vigas 12 · Lajes 4 (nenhuma em Outros)
- Estacas: ESTACA 4M N1 ø5 **Estribo quadrado 11×11** C=55 qtd 175, N2 ø10 **Reta 150** qtd 100;
  ESTACA 6M N1 Estribo 11×11 qtd 533, N2 **Reta 300** qtd 164 (cobrança total 1.379,0 kg)
  (a armadura da estaca é reta: 110 + 40 / 240 + 60 são trechos alinhados da mesma barra, não dobra)
- Formatos da fundação: Estribo 68 · U 36 · Reta 41 · L 17 · Grampo 10 · Grampo S 5 · Suspensão 1
- VB15/VB18/VB22/VB26 N3 ø6,3 C=80 (1 peça cada): Estribo **14×20** desde 2026-11-29f (antes 14×25; o desenho não
  cota esse estribo perto da chamada; 14×20 fecha com os ganchos: 68 + 14 ≈ 80) — a confirmar com o usuário
- Cobrança total 1.378,9 kg
- Blocos: B7…B12 (×4), B1…B16 (×9), B15…B17 (×2); ex. N6 ø8 Estribo 36×36 qtd 36
- P15…P17 (×2): N1 Grampo S 18 (C proj. 23), N8 Estribo 8×53 qtd 6, N12 Reta 129 qtd 12
- LFP1 (Lajes): N1 ø5 U 10/60/10 qtd 132, N2 Reta 247 qtd 21, N3 ø6,3 314 qtd 54, N4 434 qtd 38
- Só 1 posição sem cota (LFP1 N2 reta) — normal

## projeto-dwg-rev06.dwg — DWG do AutoCAD 2000 (51 MB), tabelas do Eberick (leitor 2026-11-29h, LibreDWG)
- Leitura ~20–25 s · desde 2026-11-29i: **363 posições em 45 elementos · 8.210 peças · 6.626,8 kg · "Confere"**
- 15 tabelas "Elemento" conferem uma a uma com o próprio resumo; conferência geral confere nas 9 bitolas (ø4,2 a ø25)
- Tabela de pilares com grupos de iguais: "(x5):" / "(x6):" após o "Total+10%" multiplicam SÓ o bloco anterior;
  nome do grupo em várias linhas soma os elementos (ex.: P6=P13=P14=P15 + P18=P34 = 6 → ×6)
- P23=P24=P27 N19/N20 ø10 "VAR." → média (q42 C190, q48 C175)
- Estacas do texto: ESTACA Ø310 N1 ø12,5 Reta 300 q330 (3 × 110) · N2 ø5 **Estribo circular** Ø16,9 + transpasse 7 = C 60, q2310 (21 × 110)
- Lajes L1–L4 não têm armação detalhada neste DWG (só os nomes)

## vigas-lista-de-ferros-r02.pdf — vigas V1…V6, "LISTA DE FERROS" (2026-11-29f)
- Chamadas em pedaços ("N 1" "3" "Ø" "10" "C=" "698"), às vezes sem C= (vem da lista); cabeçalho em 2 linhas
- 16 posições em 5 elementos · 162 peças · 164,9 kg · cartão "Confere" · tudo na etapa Vigas
- Conferência: ø6,3 176,3 m · ø10 103,7 m · ø12,5 28,0 m · ø16 19,5 m — todas "confere"
- V1/V2 N1 ø10 U 50/598/50 (3+3) · V1 N2 ø16 U 25/600/25 · V2 N3 ø12,5 U 21/598/21 · V3 N4 U 32/361/32, N5 U 16/363/16
- V4…V5 N6 U 40/216/29, N7 U 16/218/16 · V6 N8 U 30/360/30, N9 U 14/362/14, N10 ø12,5 Suspensão 41/13/12
- Estribos: N11 14×54 (V1 38 + V2 36) · N12 14×34 (V3 15 + V6 16) · N13 16×44 (V4…V5 24)

## armacao-1-folha-r01.pdf — laje térreo, tabela por seções (leitor lerTabelaSecoes, 2026-11-29b)
- Colunas AÇO · POS · BIT · QUANT · COMPRIMENTO (UNIT/TOTAL); 4 seções; POS recomeça em cada seção
- 53 linhas em 4 elementos · 611 peças · 537,0 kg · tudo na etapa Lajes
- Elementos: LAJE TERREO - NEGATIVA PRINCIPAL (8 pos.), NEGATIVA SECUNDARIA (4), POSITIVA PRINCIPAL (6), POSITIVA SECUNDARIA (6)
- VAR distribuídas pelo desenho (POSITIVA PRINCIPAL):
  - N2 ø8 e N6 ø8: 13 barras C/10, 33 a 132 + dobra 15 → cortes 48, 56, 65, 73, 81, 89, 98, 106, 114, 122, 131, 139, 147
    (= 1.269 cm cada; a tabela dizia 1.417)
  - N4 ø10: 6 barras C/15, 383 a 585, sem dobra → 383, 423, 464, 504, 545, 585 (= 2.904 cm; a tabela dizia 2.226)
- 4 posições VAR sem faixa no desenho (POSITIVA SECUNDARIA N2, N3, N5, N6) ficam pela média da tabela
- Conferência: ø8 confere · **ø6,3 17,0 m × 1.461 m diverge** (erro do projeto: o resumo tem ø6,3 que a tabela não
  detalha) · **ø10 107,2 m × 100 m diverge** (porque a N4 vale o desenho, e não a tabela) — os "2 a revisar"
- Formatos entram como reta (o desenho não traz as dobras)

## armacao-terreo-secoes-r01.pdf — vigas V100…V108, tabela por seções com títulos curtos (leitor 2026-11-30a)
- Títulos de seção curtos ("V100") à esquerda da tabela; texto de desenho vizinho na mesma altura não atrapalha (V107)
- **93 posições em 9 elementos (V100…V108) · 1.062 peças · 1.575,8 kg** · "2 a revisar" (bitolas do desenho ≠ resumo)
- Chamadas em pedaços ("3" "N1" "Ø 12.5" + "C=895" na linha de baixo; "2x3 N5 Ø 5") montadas e ligadas à viga pelo
  título grande mais próximo; a numeração do desenho NÃO é a da tabela → liga por elemento + C (folga 1%) + bitola
- **Vale o desenho** (usuário): C, bitola e formato do desenho; quantidade da tabela (aviso se a soma do desenho difere)
- V100 N1 L 865/30 C=895 (tabela 900) · V100 N6 Estribo 13×54 ø5 C=162 (tabela ø6,3 C=163) · V104 N14 ø8 Estribo 13×54

## escada-1pav-r00.pdf — escada, tabela de UMA seção ("Planta Escada-1 - 1PAV") e barras de vários trechos (leitor 2026-12-04a)
- 10 posições em 1 elemento · 129 peças · 139,2 kg de corte · **"Confere"** (resumo em metros inteiros: até 0,5 m confere)
- Tabela sem nome de elemento → liga cada posição à chamada de mesmo N + bitola + C. Chamadas em pedaços com o
  espaçamento no meio ("6" "N1" "Ø 12.5" "C/20" "C=308") e chamadas INCLINADAS ao longo da barra (texto a 33°)
- N1 ø12,5 U 11/286/11 (dobra mínima → 12,5) · N2 ø6,3 U 11/286/11 · N4 ø8 U 9/121/9 (13 + 16 = 29) · N6 ø6,3 U 9/121/9 (30)
- Formato do projeto (F:@…, cotas do desenho que somam exatamente o C, ângulos pela direção das cotas):
  N3 ø10 20 + 272 + 137 + 12 = 441 · N5 ø6,3 11 + 34 + 309 + 34 + 11 = 399 · N7 ø10 12 + 44 + 152 + 12 = 220 ·
  N8 ø10 12 + 332 + 86 + 12 = 442 · N9 ø8 23 + 310 + 37 + 11 = 381 · N10 ø8 11 + 37 + 120 + 11 = 179
- Os outros PDFs de teste não mudam nada com este leitor (conferido linha a linha)

## Leitor 2026-12-04b — PRIORIDADE DO DETALHAMENTO (pedido do usuário)
- Na tabela por seções ligada ao desenho, **quantidade também vem do desenho** (soma das chamadas); a tabela só compara.
- armacao-terreo-secoes-r01.pdf passa a dar **93 posições · 1.042 peças · 1.702,6 kg · "4 a revisar"** (conferência por
  bitola agora compara o desenho com o resumo da tabela) · guia **Divergências (42)** com recortes da tabela e do desenho.
  Quantidades que mudaram (tabela → desenho): V100 N6 141 → 145 · V101 N5 59 → 49 · V102 N8 3 → 5 · V102 N9 3 → 8 ·
  V102 N10 3 → 5 · V103 N3 3 → 4 · V108 N5 94 → 70
- Os outros PDFs não mudam (escada: desenho = tabela).

## Leitor 2026-12-04c — ESTRIBO COM TOPO DUPLO (reforço da parte de cima, pedido do usuário)
- Regra: C do projeto ≈ perímetro + A (a medida de cima) + 2 ganchos → `td` = topo duplo (A ≥ 8, folga ±4 cm).
- armacao-terreo-secoes-r01.pdf: 12 estribos com topo duplo — V100 N6 ø5 13×54 C162 · V101 N5 ø6,3 13×54 C163 ·
  V104 N3 ø5 13×54 C162 · V104 N7 ø8 12×37 C125 · V104 N14 ø8 13×54 C165 · V104 N15 ø6,3 13×64 C183 ·
  V105 N5 ø8 13×54 C165 · V106 N6 ø6,3 13×54 C163 · V106 N8 ø8 13×54 C165 · V106 N9 ø5 13×54 C162 ·
  V107 N3 ø5 13×54 C162 · V108 N5 ø6,3 13×54 C163. V106 N15 ø5 13×15 C76 continua estribo simples.
  V104 N3, V106 N8 e V106 N9 saíam como barra reta e agora são estribo 13×54. Totais iguais (93 pos · 1.042 peças · 1.702,6 kg).
- Os outros PDFs não mudam (conferido linha a linha).
