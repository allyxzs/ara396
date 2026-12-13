# ARA 396 — Análise harmônica e wavelets em APL

![logo](assets/logo.svg)

**O sinal, fio a fio**

![demo](assets/demo.gif)

Um tear de tecelagem artesanal: fios de urdidura esticados, a trama
passando por cima e por baixo, e o sinal de exemplo
`x = 4 6 10 12 8 6 5 5` desmanchado escala por escala — médias e
diferenças de Haar, a multirresolução completa, o filtro de
Daubechies D4, a identidade de Parseval guardando a energia,
compressão pelos maiores coeficientes e limiarização contra o ruído.
Todo o núcleo matemático é escrito em **APL** (GNU APL 2.0), a
linguagem dos arranjos: cada escala é uma operação sobre o vetor
inteiro, sem laço sobre amostras.

![print](assets/print.png)

![gráfico](assets/grafico.svg)

> **Nota de transparência (troca de linguagem):** o plano original do
> ARA 396 era a linguagem **K** (ngn/k), mas o download do fonte foi
> bloqueado por uma checagem de segurança. O **APL** entrou como
> substituto — é inédito na família ARA (J, BQN e Uiua já foram
> usados; APL, não) — e a troca fica registrada aqui e nas ressalvas,
> a confirmar antes da publicação.

## Perguntas e respostas

| Pergunta | Resposta |
|---|---|
| Haar de `x = 4 6 10 12 8 6 5 5`, um nível? | aproximações **7,071068 15,556349 9,899495 7,071068**; detalhes **−1,414214 −1,414214 1,414214 0** |
| Multirresolução completa (3 escalas)? | **19,798990 2,828427 −6 2 −1,414214 −1,414214 1,414214 0** |
| Energia do sinal × energia dos coeficientes? | **446 = 446** (Parseval); por escala: 392 + 8 + 40 + 6 |
| Filtro passa-baixas de Daubechies D4? | h = **0,482963 0,836516 0,224144 −0,129410**, soma **√2**, norma 1 |
| D4 de x, um nível (fronteira periódica)? | aproximações **7,639474 15,884519 9,356473 6,717514**; detalhes **0,707107 −0,189469 −0,612372 −1,319479** |
| Compressão guardando só o maior coeficiente? | erro L2 **7,348469**, energia retida **87,8924%** |
| Guardando os 2 maiores? | erro **4,242641**, retida **95,9641%**, reconstrói 4 4 10 10 7 7 7 7 |
| Guardando os 4 maiores? | erro **2,449490**, retida **98,6547%** |
| Ruído alternado ±0,8 sobre degrau 5→9: limiar duro 1,5? | recuperação **exata** (detalhes de Haar = 1,131371 < 1,5) |
| E limiar suave 1,0? | erro cai de **2,262742** para **0,262742** |
| Magnitudes da DFT de 8 pontos? | **56 13,382655 5,830952 0,951076 2 0,951076 5,830952 13,382655** |

## Como rodar

Requer o GNU APL 2.0 (tarball oficial em
<https://ftp.gnu.org/gnu/apl/apl-2.0.tar.gz>), compilado com
`./configure --prefix="$HOME/apl-ara396" --disable-dependency-tracking`,
`make` e `make install`. O lançador procura, nesta ordem: `$APL_BIN`,
`~/apl-ara396/bin/apl`, `./apl/bin/apl` e `apl` no PATH. O lançador
roda o interpretador num diretório temporário, para o GNU APL não
deixar um `.apl.history` vazio no diretório corrente.

```sh
chmod +x bin/ara396
./bin/ara396 --version
./bin/ara396 demo
./bin/ara396 compressao 2
make test
make serve   # http://127.0.0.1:3960
```

Saída real de `./bin/ara396 haar`:

```text
Fio 1 — Haar, um nível (médias e diferenças, ortonormal)
  aproximações a = 7.071068 15.556349 9.899495 7.071068
  detalhes     d = -1.414214 -1.414214 1.414214 0.000000
  a_i=(x2i+x2i+1)/sqrt(2), d_i=(x2i-x2i+1)/sqrt(2)
  sinal constante 7: detalhes = 0.000000 0.000000 0.000000 0.000000
  rampa 1..8: detalhes = -0.707107 -0.707107 -0.707107 -0.707107
  inversa do nível: 4.00 6.00 10.00 12.00 8.00 6.00 5.00 5.00
```

Saída real de `./bin/ara396 compressao 2`:

```text
Compressão com k=2
  erro L2 = 4.242641
  energia retida = 95.9641%
  reconstrução: 4.00 4.00 10.00 10.00 7.00 7.00 7.00 7.00
```

## Comandos

| Comando | O que faz |
|---|---|
| `--version` | `ARA 396 1.0.0` |
| `demo` | demonstração determinística completa (47 linhas) |
| `haar` | um nível de Haar, constante, rampa e inversa |
| `multi` | multirresolução completa e energia por escala |
| `daubechies` | filtro D4, um nível, inversa e momentos nulos |
| `compressao [k]` | tabela k=0..8 ou detalhe de um k (0 a 8) |
| `parseval` | energia no sinal, em Haar, em D4 e na DFT |
| `fourier` | magnitudes da DFT de 8 pontos |
| `grafico` | SVG do sinal e dos coeficientes (stdout) |
| `pagina` | página HTML do tear (stdout) |
| `api <rota> [k]` | JSON: `resumo`, `haar`, `multi`, `daubechies`, `compressao`, `parseval`, `fourier` |
| `testes` | 134 verificações internas em APL |
| `ajuda` | ajuda |

## Web e API

`make serve` sobe um despachante Python mínimo em **127.0.0.1:3960**
(o núcleo é todo APL; o despachante só repassa rotas, porque o GNU
APL de linha de comando não expõe um servidor HTTP simples sem
bibliotecas adicionais). A página é o pano no tear: linho cru,
urdidura colorida nas bordas, tabelas de coeficientes.

- `GET /` — página do tear
- `GET /api/resumo`, `/api/haar`, `/api/multi`, `/api/daubechies`,
  `/api/parseval`, `/api/fourier` — JSON
- `GET /api/compressao?k=2` — JSON com erro e reconstrução
  (`k` de 0 a 8; fora disso, 400)
- rota desconhecida: 404; método diferente de GET: 405

Exemplo real de `GET /api/compressao?k=2`:

```json
{"k":2,"erro_l2":4.242641,"energia_retida_pct":95.9641,"reconstrucao":[4.000000,4.000000,10.000000,10.000000,7.000000,7.000000,7.000000,7.000000]}
```

## A matemática, fio a fio

**Fio 1 — Haar.** Cada par de amostras vira média e diferença,
normalizadas por √2 para a transformada ser ortonormal:
a_i = (x₂ᵢ + x₂ᵢ₊₁)/√2, d_i = (x₂ᵢ − x₂ᵢ₊₁)/√2. Sinal constante tem
detalhes zero; rampa tem detalhes constantes −0,707107. Em APL, um
nível é reshape para pares e redução: `+/M` e `-/M` sobre a matriz
4×2 — o vetor inteiro de uma vez.

**Fio 2 — multirresolução.** Repetir Haar só nas aproximações gera
a pirâmide [a₃, d₃, d₂, d₁]: uma média global (19,798990 = 56/√8),
um detalhe de escala 4 (−6, o salto entre os blocos de médias 5 e
11), detalhes de escala 2 e os de escala 1. A inversa desfaz escala
por escala e devolve x exatamente.

**Fio 3 — Parseval.** Transformada ortonormal conserva energia:
Σx² = Σc² = 446, repartida em 392 (média) + 8 + 40 + 6 por escala.
É essa identidade que faz a compressão ser honesta: o erro L2 de
descartar coeficientes é a raiz da energia descartada.

**Fio 4 — Daubechies D4.** O menor filtro com 2 momentos nulos:
h = ((1+√3), (3+√3), (3−√3), (1−√3))/(4√2), soma √2, norma 1,
ortogonal ao próprio deslocamento de 2; g_k = (−1)ᵏh₃₋ₖ anula
constantes e retas (Σg = Σk·g_k = 0), onde Haar só anula
constantes. Um nível com fronteira periódica também conserva os
446 de energia e inverte exatamente.

**Fio 5 — compressão.** Guardar os k maiores coeficientes em módulo
é a melhor aproximação com k termos numa base ortonormal. Com
k=2 (a média e o detalhe −6), retém-se 95,9641% da energia e a
reconstrução é o degrau 4 4 10 10 7 7 7 7. Como um coeficiente é
zero, k=7 já é exato.

**Fio 6 — limiarização.** Ruído alternado ±0,8 sobre o degrau
5 5 5 5 9 9 9 9 produz detalhes de Haar todos iguais a 1,131371.
Limiar duro em 1,5 zera os detalhes e recupera o degrau exatamente;
limiar suave em 1,0 encolhe os detalhes e o erro cai de 2,262742
para 0,262742. É a ideia de Donoho–Johnstone em miniatura.

**Fio 7 — Fourier × wavelet.** A DFT de 8 pontos (produto externo
de ângulos em APL) espalha o salto por todas as frequências;
a wavelet o concentra num coeficiente localizado em escala e
posição. Parseval vale nos dois mundos: (1/8)Σ|X_k|² = 446.

## Testes

```sh
make test
```

134 verificações internas em APL (âncoras de Haar, multirresolução,
D4, Parseval, compressão k=0..8, limiarização, DFT, formatação —
conferidas independentemente em Python) e 27 testes de integração
em shell, incluindo o `grafico.svg` byte-idêntico ao gerado pelo
núcleo.

## Estrutura

```text
bin/ara396            lançador (localiza o GNU APL)
src/ara396.apl        núcleo completo em APL
src/web.py            despachante web mínimo (127.0.0.1:3960)
tests/testes.sh       integração
tools/make_gifs.py    gera demo.gif e print.png da demo real
assets/               logo.svg, grafico.svg, demo.gif, print.png
```

## Ressalvas honestas

- **Troca de linguagem:** o plano era K (ngn/k); o download do fonte
  foi bloqueado por checagem de segurança e o APL (GNU APL 2.0,
  tarball oficial do ftp.gnu.org) entrou como substituto inédito na
  família, a confirmar antes da publicação. Nada do núcleo é K.
- O sinal de exemplo tem 8 amostras de propósito: todas as contas
  cabem na página e conferem à mão. As funções de Haar e
  multirresolução aceitam qualquer comprimento potência de 2; o D4
  e a DFT estão escritos para 8 pontos.
- O D4 usa fronteira periódica (o filtro dá a volta no fim do
  sinal); outras fronteiras (reflexão, zero) mudam os coeficientes
  das bordas.
- A compressão é didática: guardar os k maiores coeficientes sem
  codificar posições nem quantizar — não é um codec (JPEG 2000 usa
  CDF 9/7, não Haar).
- A limiarização usa limiares escolhidos à mão para o exemplo; na
  prática o limiar vem de estimativa do ruído (ex.: MAD dos
  detalhes finos).
- Cada invocação relê o fonte APL; o custo é o da partida do
  interpretador, sem simulações longas. O CI compila o GNU APL 2.0
  do zero a partir do tarball oficial, o que leva alguns minutos.

## Licença

MIT © 2026 allyxzs. Veja [LICENSE](LICENSE).
