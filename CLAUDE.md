# QuantixPro (antigo V SOFT) — planilhamento e gestão estrutural (corte e dobra de aço)

Sistema web de um arquivo só (`index.html`), publicado no GitHub Pages pelo repositório
**DaniielDevs/Central-CDA** (público). Banco e arquivos no Supabase (projeto "Controle de CDA").
Toda a conversa com o usuário é em **português do Brasil**, em linguagem simples (ele não é programador).

## Estrutura da pasta
| Caminho | O que é | Vai para o GitHub? |
|---|---|---|
| `index.html` | o sistema inteiro (HTML + CSS + JS) | sim |
| `config.js` | URL e anon key do Supabase (pública por natureza; quem protege é o login + RLS) | sim |
| `supabase/*.sql` | SQL do banco (rodar no SQL Editor; pode rodar de novo sem perder dados) | sim |
| `revisoes/` | pacotes `.json` baixados em Configurações → Revisões do leitor (PDF + leitura + correções) | **NUNCA** |
| `testes/pdfs/` | PDFs reais de clientes usados para testar o leitor | **NUNCA** |
| `testes/esperado.md` | o que cada PDF de teste deve dar (regressão) | sim |

O repositório é **público**: nunca commitar PDFs, pacotes de revisão, nomes/e-mails de clientes ou senhas.
Isso vale também para as **mensagens de commit** e para `testes/esperado.md`: use os nomes neutros dos arquivos de teste
(ex.: "projeto-dwg-rev06"), nunca o nome do arquivo/obra/cliente original.

## Como funciona (resumo)
- **Marca**: QuantixPro (paleta #0A1F44 · #1E5EFF · #FFC300 · #F4F6FA · #C9D1DA · #2E3440). Em Configurações → Identidade visual
  o cliente põe a logo (`S.cfg.logoCli`, reduzida a 600×200) e as cores saem dela (`coresDaLogo` → `S.cfg.cores = {steel, acc, blue}`,
  ajustáveis); `aplicaTema()` aplica no render. Chaves do localStorage continuam `vsoft_*` (não trocar: perde dados).
- **Impressos de produção (romaneio de corte, resumo, etiquetas)**: medida abaixo de 1 m em **cm inteiro** (9 → "9", 84 → "84"),
  de 1 m para cima em metros com vírgula (120 → "1,20") — `mtR(cm)`, desenho com `desenho(x,true,'r')` (2026-12-03).
- **Medidas nas outras telas: sempre em metros com 2 casas** (55 cm → 0,55; 300 → 3,00), pedido do usuário. Por dentro tudo
  continua em **cm** (leitores, regras, pesos). Mostrar com `mt(cm)`, campo com `mIn(cm)` e ler o digitado com `deM(m)`
  (arredonda ao cm).
- Módulos: Painel, Importar projeto, Orçamentos, Pedidos e romaneio, Plano de corte, Produção, Expedição, Estoque, Financeiro,
  Regras e preços, Configurações.
- **Produção**: planilha por pedido (peso por bitola), situação por seletor; clicar no pedido marca as bitolas cortadas
  (`p.cortes[bit] = data`, "cortado hoje"); todas cortadas → Concluído; entrega editável na linha. Pedidos começam no nº 1 (`cfg.ped1`).
- **Romaneio de corte**: modelo da empresa, separado por bitola (folha por bitola), medidas em metros; etiquetas do tamanho de
  `cfg.etq` com 2 faixas destacáveis "Pedido Nr. / O.S.".
- **Regras e preços** (`#regras`, `S.cfg.regras` + `S.cfg.bitolas[bit] = {kgm, aco, cd, arm, acr, gan, trp, dgs, rolo}`;
  gan/trp/dgs = gancho do estribo, transpasse do estribo redondo e dobra do grampo S da bitola em cm (vazio = padrão 10φ, mín. 7);
  `cfg.precosHist` = histórico de mudanças de preço; `rolo` = bitola
  cortada do rolo pela máquina: plano e estudo de corte sem barras e sem perda): gancho do estribo
  (× bitola, mín. cm), transpasse do estribo redondo, dobra do grampo S, peso por metro (vazio = NBR 7480) e preços por kg.
  Valor = peso de cobrança × (aço + corte e dobra), etapa **Armado** soma também o armado. Não há mais preço R$/kg por
  orçamento (o do cliente só vale para pedido manual). Pedido gerado da etapa guarda o R$/kg médio.
- **Orçamento**: item = **elemento** (ESTACA 4M, P1…) com as peças dentro; `et.elems[elem] = {n, desc}` (n = nº de
  elementos; padrão: `l.mult` que o leitor grava em toda linha — 25 x, (x6), 110 peças, 1 = único; orçamento antigo
  sem `mult` → `completarNElem` relê o arquivo guardado na nuvem uma vez por etapa (`et.multOk`); sem arquivo → MDC).
  Na tela do item a quantidade de cada peça é **por elemento**; o total (q) só aparece na ordem de corte. `et.serv` = 'cd' | 'arm' (por etapa). Clicar na etapa abre
  "Itens da Etapa"; ⋯ do item abre "Detalhes do Item" (rascunho `DR`, edita descrição, quantidade, peças e medidas).
- Dados: `localStorage` + Supabase (tabela `cda_dados`, uma linha por chave: cfg, clientes, pedidos, planos, romaneios, mov, correcoes, orcamentos).
  Salvamento com versão (`rpc cda_salvar`); conflito → junção em 3 vias por `id` (`junta()`), números repetidos renumerados.
- Login Supabase Auth; acesso por empresa via `cda_membros (user_id, empresa_id)`. Empresa atual: `empresa-demo`.
- **Níveis de acesso** (`supabase/quantix-acessos.sql`, também em `SQL_ACESSOS` no site): `cda_admins` = administrador do
  sistema (todas as empresas, seletor de empresa no menu, Configurações → Empresas e usuários, revisões de todas);
  `cda_membros.papel` = 'gerente' (tudo da empresa, Regras e preços, libera usuários) | 'usuario' (`abas[]` + `poderes[]`:
  valores, excluir, fechar, producao). O banco confere gravação por chave (`cda_pode_gravar`: cfg só gerente/admin).
  No site: `PERM`, `ADMIN`, `ehGerente()`, `pode()`, `podeAba()`, `podeGravar()`; sem nuvem = acesso total.
  Contas: só o administrador cria (Supabase → Authentication → Add user) e liga à empresa; 1º acesso obriga trocar a
  senha (`user_metadata.senha_trocada`). Teste local com `mock2.js` (Supabase simulado com as mesmas regras).
- PDFs guardados no Storage, bucket `projetos`, caminho `{empresa}/projetos/{hash}_{nome}.pdf`.
- Revisões do leitor: tabela `cda_revisoes` (dados = pacote da leitura, arquivos = refs dos PDFs).

## Leitores de PDF (função `importarArquivos`)
1. `lerTabelaAco` — tabela do Eberick (Elemento · Pos. · Diam. · Q. · Dob. · Reta · Dob. · Comp. · Total).
   Grupos de iguais: "(x6):" logo após o "Total+10%" multiplica só o bloco anterior (q, kg, total); nome do grupo em
   várias linhas é juntado se somar os N elementos. "VAR." → comprimento = total ÷ quantidade.
   `lerEstacasTexto` — "Quantidade de estacas - 110 peças" + "03 Ø 12.5 mm c= 3.00 m" + "Estribos - Ø 5.0 c/15 c = 60".
2. `lerRelacaoAco` — "Relação do aço" TQS/AutoCAD (AÇO · N · DIAM · QUANT/Q · C.UNIT/UNIT · C.TOTAL).
   Quantidade por elemento vem das chamadas do desenho (`2 N3 ø10.0 C=520`).
   - Títulos de desenho: `P1`, `VB32 (20 x 30)`, grupos de iguais `P3=P5=P13=P16`, `B1=...=B16`, `PP1=...=` quebrado em 2 linhas.
     Chamada vale para UM elemento → quantidade = chamada × nº de elementos do grupo.
   - Cabeçalho acima da tabela: `VB32 VB34` ou `4xB12 9xB16` (nomes) ou `25 x` (estacas iguais, liga por multiplicador).
   - Estacas: título "Estaca Strauss … 4 m" + "25 x" → elemento `ESTACA 4M`, ×25.
   - Lajes: etiqueta `L1/LR1/LFP1` no meio do painel; chamada mais perto dela do que do título → laje.
   - Títulos lado a lado com décimos de diferença na altura contam como mesma linha.
   - Também lê "LISTA DE FERROS" (POS. · Ø · QUANT. · UNIT. · TOTAL, cabeçalho em 2 linhas) e "RESUMO DE AÇO CA-50A".
   - `juntarChamadas`: chamadas em pedaços na mesma linha ("N 1" "3" "Ø" "10" "C=" "698") viram "3 N1 ø10 C=698";
     sem "C=" o comprimento vem da tabela pela posição+bitola. Só junta se houver "Ø"/"C=" soltos (não mexe no TQS).
   - Estribo pode ser achado no CORTE acima da chamada (perímetro + 2 ganchos de 10φ, mín. 7, ≈ C).
   - Cotas verticais alinhadas que somam o C = barra reta em trechos (estaca); pernas verticais curtas = U de viga.
   - **Prioridade do detalhamento** (tabela por seções): bitola, C, formato e QUANTIDADE vêm do desenho; a tabela só compara.
     Cada diferença vai para a guia **Divergências** da importação (`l.divs`, `l.loc`, `IMP.divsSoltas` = chamada sem linha na
     tabela) com recortes do PDF (`recortarDivs`: linha da tabela em amarelo, chamada em vermelho), tela de carregamento com
     previsão (ritmo aprendido em `vsoft_ritmoImg`) e impressão (`imprDivs`). Imagens não vão para a nuvem.
   - **Sem divergência** (e com resumo no projeto): guia **"Resumo × projeto"** — resumo do sistema SEPARADO por tabela do projeto
     (`gruposResumo`: mesmo arquivo + página + tabela `l.tabI`), cada um com "Contempla:" (elementos) em destaque; por bitola (peças, m, kg,
     kg+10%, valor lido do projeto) ao lado da IMAGEM da tabela de resumo de cada prancha (`resumoBox` → `IMP.resumoLocs` → `I.resImgs`,
     recortada em `recortarDivs`); botão **Imprimir resumo** (`imprRes`).
   - **Barra de vários trechos** (`formaPorCotas`, escada): 4 a 6 cotas perto da chamada que somam EXATAMENTE o C e formam
     uma barra contínua (meio de cada cota no meio do trecho, texto na direção do trecho, mesma escala) → "formato do projeto"
     `F:@<ângulo do 1º trecho>|<medida>/<dobra>;…` (`ehProj`/`fmtProj`; o desenho vai no próprio código, não depende dos
     formatos da empresa), medidas em A, B, C, D… Tabela de uma seção só sem nome de elemento → liga por N + bitola + C.
   - **DWG/DXF** (`lerCad`): lidos com a biblioteca LibreDWG (npm `@mlightcad/libredwg-web@0.9.5`, GPL-3.0, autorizada
     pelo usuário; baixada da jsDelivr só quando se importa DWG/DXF). TEXT/MTEXT/DIMENSION viram a mesma lista de itens
     do PDF (y invertido, escala para letra ≈ 6, "%%c" → "Ø", formatação do MTEXT removida, ângulos ≈ 0/90 arredondados).
3. `lerChamadas` — prancha SEM tabela: só as chamadas × peças iguais (`(21 X)`, `9 BLOCOS NO TOTAL`).
   O V SOFT monta o levantamento (resumo por bitola, kg, valor) para orçamento.

## Regras de armação ensinadas pelo usuário (não mudar sem ele pedir)
- **Estribo circular** (estaca): corte = π × diâmetro + transpasse (10φ, mín. 7 cm); o diâmetro sai do C do projeto
  (C 60, ø5 → Ø (60 − 7) ÷ π = 16,9). Mudar diâmetro ou transpasse na conferência recalcula o corte.
- **Grampo S** (grampo de pilar, barra curta sem cota, ex. `24 N3 ø5.0 C=24`): largura = largura do estribo do mesmo
  elemento; duas dobras invertidas a **45°** de **10× a bitola** (ø5 → 5 cm). Corte = A + 2 dobras (10+5+5 = 20),
  mesmo que o projeto diga outro C (mostra "C proj. 24 → 20"). Desenho em S com as dobras a 45°.
- **Bloco com estribos em X**: a cinta é o estribo que vai por fora (maior menor-lado). Estribo do bloco mais largo que a
  cinta está na diagonal: largura = hipotenusa da cinta − **2 ×** bitola da cinta, arredondada ao cm mais próximo
  (46×46 ø8 → 65,05 − 1,6 = 63,45 → 63). Se diferir do projeto, corrige largura e corte mantendo os ganchos.
- **Barras variáveis (VAR) com faixa no desenho** ("13 N2 Ø 8 C/10 C=VAR … VAR DE 33 A 132"): distribuição
  **uniforme** entre a menor e a maior (passo igual, cada medida arredondada ao cm) + a **dobra** desenhada junto da
  barra (ex.: 15) em cada uma; o espaçamento (C/10) define a largura da distribuição (12 × 10 = 120 cm).
  **Vale o desenho** mesmo que o total da tabela seja outro (mostra aviso). Cada barra vira uma linha (VAR i/n) e há
  um desenho da distribuição (conferência, orçamento, levantamento e romaneio de corte). VAR sem faixa → média da tabela.
- **Dobra mínima por bitola** (2026-12-03): a coluna "Dobra mínima" de Regras e preços (antiga "Dobra grampo S", campo `dgs`,
  padrão 10φ) vale para **todas** as peças. Ao subir o projeto (`dobraMinima`, antes de `aplicarCorrecoes`), perna da ponta menor
  que o mínimo (L: A e B · U: A e C · grampo: A · suspensão: A · formato criado: 1º e último trecho) vira o mínimo; o corte aumenta
  a diferença, o C do projeto fica em `compProj` e a linha ganha `dobMin` (selo "dobra mín. · C proj. → "). Correção do usuário vale mais.
- Estribo: corte = perímetro + 2 ganchos (padrão 10φ, mín. 7 cm — cada empresa ajusta em Regras e preços, `ganchoE`).
- **Estribo com topo duplo** (2026-12-04, reforço da parte de cima): a barra passa 2× pela parte de cima (A). Corte = 2A+2B+A+2 ganchos,
  cobrança = perímetro + A + acréscimo, 6 dobras. Leitor marca `l.td` quando o C só fecha somando mais um A (`topoDuplo`);
  na ficha da peça há a caixinha "Topo duplo"; desenho como no projeto (estribo na proporção real, "tampa" inclinada por cima saindo da parede direita; a barra de cima NÃO chega na parede direita: para antes e dobra 90° para baixo (gancho por dentro); acima de 1 m a proporção é só visual, até 3 × 1); impressos dizem "topo duplo".
  Cobrança do estribo: perímetro + acréscimo por bitola (padrão 5→10, 6,3→14, 8→14, 10→18; ajustável). Barras: soma das cotas.
- Tipo de aço: o do projeto; senão bitolas comerciais CA-50 (6,3/8/10/12,5/16/20/25/32/40) e o resto CA-60.
- Etapas da obra (ordem): Estacas, Blocos, Sapatas, Vigas baldrames, Pilares, Vigas, Lajes, Escadas, Outros.
  O cliente fecha orçamento **por etapa**; fechar etapa gera o pedido só dela.

## Fluxo de revisão do leitor (quando o usuário pedir "corrige a revisão")
1. Ler o pacote em `revisoes/*.json` (campos: `obs`, `linhas[].lidoPeloLeitor` vs valores corrigidos, `removidas`, `pdfs[].base64`).
2. Salvar o PDF em `testes/pdfs/` com nome neutro (sem nome de cliente), reproduzir a leitura (servidor local + navegador do app, pdf.js igual ao do sistema).
3. Corrigir o leitor **de forma geral** (regra que sirva para outros projetos), nunca um remendo só para aquele arquivo.
4. Rodar **todos** os PDFs de `testes/pdfs/` e conferir com `testes/esperado.md` (nada pode piorar). Atualizar o esperado.
5. Atualizar `VERSAO_LEITOR` no `index.html`, explicar ao usuário em linguagem simples, e pedir aprovação antes de publicar.
6. Depois de publicado, o usuário marca a revisão como "Resolvida" em Configurações.

## Testes
Servir a pasta com um servidor local simples e abrir no navegador do app; importar o PDF pelo `#impF`
(DataTransfer) e ler a tabela de posições. Para testar nuvem sem tocar no banco real, usar um Supabase simulado
(auth, `cda_dados`, `cda_revisoes`, storage) injetado no lugar do `config.js`.

## Publicação
Hoje: o usuário sobe `index.html` (e `config.js` quando mudar) em Central-CDA → Add file → Upload files → Commit,
e aperta Ctrl+F5 no site. Mudanças no banco: rodar o SQL em `supabase/` antes de publicar.
Nunca publicar sem o usuário aprovar.

## Mudanças de 2026-12-01 (pedidas pelo usuário)
- **Detalhes do Item → Peças** em formato de ficha (estilo V SOFT): lista em cima; embaixo Peça · Formato (código + seletor + desenho) · Medidas.
  Incluir peça sai **sem posição, sem quantidade e sem formato** (`pecaVazia`); salvar exige posição, formato, A e quantidade.
  Campo **Gancho (G)** por peça (`l.gan`, cm) no estribo e no grampo S: vazio/igual à regra = regra da empresa (`ganPeca`, `ganRegra`).
- **Formatos**: cada um tem código (`FCOD`: 01 Reta … 09 Suspensão); digitar o código na ficha troca o formato (`fmtPorCod`).
  Formatos criados em Regras e preços: `S.cfg.formatos=[{id,cod,nome,segs:[{m,ang}]}]`, peça usa `fmt:'F:'+id`, medidas A–F
  (`LETRAS`), corte = soma; `m` é só a proporção do desenho (`desLivre`), `ang` = grau da dobra (negativo = outro lado).
- **Preço único** de corte e dobra e de armado: `S.cfg.precos={cd,arm}` (`precoServ`); o aço continua por bitola.
  Sem preço único gravado, vale o valor mais repetido da tabela antiga por bitola.
- **CA por bitola** (`S.cfg.bitolas[b].ca`, CA-25/CA-50/CA-60) é o padrão de `acoDe` quando o projeto não diz.
- **Bitola incluída** pela empresa: `S.cfg.bitsExtra` (vale em tudo; `BITS` é refeito em `atualizaBits()` a cada render).
- **Materiais de revenda** (preço por unidade): `S.cfg.revenda=[{id,nome,un,preco}]`; na etapa `et.mats=[{id,mat,nome,un,preco,qtd}]`
  somam em `totEtapa().valor` (`valorMat` separado); etapa fechada guarda o preço; o pedido recebe `mats` e o R$/kg só do aço.
- **Estoque de aço retirado** (aba, Painel, baixas no plano/produção). `S.mov` antigo continua guardado (Financeiro usa o custo médio).
- **Cadastro** (`#cadastro`): clientes, vendedores (`S.vendedores`, nova chave na nuvem) e usuários (`S.cfg.usuarios=[{id,nome,email}]`:
  nome de usuário mostrado nos históricos no lugar do e-mail, `nomeUsr`). Orçamento tem vendedor (`o.vend`), sai na impressão e vai ao pedido.
- **Histórico de alterações da etapa** (`et.hist`, `logEt`, aba na tela "Itens da Etapa"): itens (diferenças por peça), serviço,
  materiais, revisão importada, fechar e reabrir. Etapa fechada é só consulta; **Voltar para Em aberto** (`reabrirEtapa`) só se o pedido
  ainda estiver em espera (o pedido é excluído e volta a ser gerado ao fechar de novo).
- Clique na etapa: o 1º só seleciona; clicar de novo na selecionada abre "Itens da Etapa".
- **Toda exclusão pede confirmação**; `confirmar(msg, fn, manter)` abre por cima da tela (Cancelar volta sem perder nada).
- SQL de acessos: chave `vendedores` e guia `cadastro` (rodar `supabase/quantix-acessos.sql` de novo).
- **Variáveis** (botão ⚡ em Medidas, `abrirVar`/`telaVar`/`gerarVar`): gera várias peças do mesmo formato mudando só UMA medida
  (lista de medidas ou de/até com nº de peças, distribuição igual ao cm); vira grupo VAR (`varGrupo`, `varIdx/varN`, `varK` = medida que varia);
  gancho, bitola, aço e quantidade iguais. "Desfazer variáveis" junta de volta numa peça.
- **Criar formato** abre editor (`telaFmt`, rascunho `FE`): código gerado pelo sistema (`proxCodFmt`), tipo `estribo` (soma + 2 ganchos da regra,
  ganchos desenhados) / `reta` / `outros`, um grau e um lado (↺/↻) por dobra, desenho ao vivo.
- Cliente não tem mais preço R$/kg: pedido manual usa a tabela de Regras e preços (`precoPed`).
- **Observações da peça** (topo dos Detalhes do Item, no lugar de Valor Unit./Total): 3 linhas automáticas — nome do projeto (obra),
  nome do item com "(n X)" e "N pos" (`obsPadrao`); o que o usuário altera fica só na peça em `l.ob`. Ao fechar a etapa vão para a peça
  do pedido em `obs3` e saem no OBS do romaneio de corte e da etiqueta (`obsPeca`).
- Formatos criados: até **8 dobras** (medidas A a I, `LETRAS`). No desenho do formato (sem medidas) cada letra fica numa bolinha sobre o
  próprio trecho; na peça (ficha, romaneio, etiqueta) a medida fica ao lado do trecho, numa caixa que não encosta na barra nem em outro
  texto, e a moldura (viewBox) abraça barra + textos. No editor, o trecho/dobra do campo em edição fica amarelo (`FE.hl`).

## Mudanças de 2026-12-03 (pedidas pelo usuário)
- **Dobra mínima** por bitola: ver "Regras de armação" (coluna antiga "Dobra grampo S" agora vale para todas as peças).
- **Produção cabe na tela** (sem rolagem lateral em 1024 px ou mais): data do pedido embaixo do número, só as bitolas com peso nos
  pedidos da lista, cliente/tipo quebram linha, abaixo de 1150 px o tipo vira "C/D"/"ARM". Botões **Etiquetas** retirados
  (no topo e na linha): o **Romaneio** já imprime romaneio e etiquetas.
- **Romaneio de corte**: ordem em botões (`ROMF.por`): **Bitola** (padrão; uma folha por bitola) · **Item** (V1, V2… V10) ·
  **O.S.** · **Tamanho de corte** — as três últimas saem numa lista só ("TODAS AS BITOLAS"); Crescente/Decrescente (`ROMF.dir`).
  O usuário NÃO quer filtros de faixa (de/até) nem o texto "Separado por bitola" — só os botões.
- **Impressos de produção (romaneio, resumo, etiquetas) sempre em MAIÚSCULAS**, inclusive cliente (CSS `text-transform`).
  Cuidado: maiúsculas alongam o texto — o "CONJUNTO NR.:" vertical já estourou a altura do cartão (31 mm); conferir altura.
- **Resumo de peças iguais** no fim do romaneio de corte (`resumoIguais`, folha própria): mesma bitola + formato + medidas +
  comprimento de corte (+ gancho) somados numa linha: Bitola · Formato · Medidas · Comp.Unit. · Qtde Total · Comp.Total · Peso.
  Sem coluna de posições e sem linha de total (pedido do usuário).
- Cartão do romaneio: **OBS** com o nome do item grande, em MAIÚSCULAS e dentro da caixa (até 2 linhas); campo **Desenho em branco**
  (o usuário vai dizer de onde vem — sai da observação). **Nº do pedido** nos impressos (romaneio, etiquetas, resumo) e na Produção =
  `numPed(p)` = nº do romaneio (`romDoPed`), senão `p.num`. Pedidos antigos são renumerados uma vez no render
  (`alinhaNumPedidos`: p.num = p.rom = nº do romaneio, e a etapa `et.pedido` acompanha; se o nº já for de outro pedido, não mexe).
  Planos de corte já gerados guardam o nº antigo dentro deles.
- **Romaneio de entrega** (Expedição → Imprimir, `romImp`): modelo do usuário — colunas O.S. (01, 02… = nº da peça no pedido) ·
  Ø · **Desenho da Peça** (cabeçalho na cor de destaque, desenho com cotas `desenho(x,true,'r')`) · Compr. (`mtR`) · Qtd. · Peso ·
  Conferência Carregamento/Descarregamento (sem coluna Elemento e sem "(Saída)/(Chegada)" — pedido do usuário);
  assinaturas só dos 2 conferentes (sem a do motorista);
  Pedido / OS = `numPed(p)` com 6 dígitos. Folha A4 inteira (194 mm × 279 mm), colunas fixas, rodapé no fim, logo do cliente no topo e no rodapé.
- Rótulo do pedido nos impressos: **"Pedido Nr."** com minúsculas (classe `.nu`, única exceção às maiúsculas).
- Letras das medidas no desenho (a, b, c…) em **minúsculas** no romaneio de corte e nas etiquetas (CSS `svg text{text-transform:none}`).
  Trecho inclinado (escada): a medida fica **inclinada junto com o trecho**, paralela, do lado oposto ao triângulo tracejado (`desLivre`).

- Cuidado ao editar com sed: comentário `//` no meio de uma linha desliga o resto dela (já aconteceu 2×); usar `/* */`.
