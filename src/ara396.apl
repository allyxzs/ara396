⍝ ARA 396 — Análise harmônica e wavelets em APL (GNU APL).
⍝ O sinal, fio a fio: Haar, multirresolução, Daubechies D4,
⍝ Parseval, compressão, limiarização e DFT para contraste.
⍝
⍝ Nota de transparência: o plano original era a linguagem K
⍝ (ngn/k), mas o download do fonte foi bloqueado por uma
⍝ checagem de segurança; o APL — inédito na família ARA —
⍝ entrou como substituto, a confirmar antes da publicação.
⍝
⍝ Uso: apl --script -f src/ara396.apl -- <comando> [arg]
⍝ (normalmente via bin/ara396, que localiza o GNU APL).
⍝ O GNU APL não usa :If/:For; laços são rótulos com desvio
⍝ calculado e condicionais usam a sintaxe →→ ←→ ←←.

⎕IO←0
⎕PW←2000

⍝ ---------- formatação ----------
∇ R←D FMTN X;S
⍝ Formata o escalar X com D casas decimais, sem espaços e com
⍝ sinal '-' comum (o APL usa ¯, que o JSON e o shell estranham).
 X←X×(|X)≥0.0000005
 S←(16 D)⍕X
 R←(S≠' ')/S
 R[⍸R='¯']←'-'
 ((2↑R)≡'-.') →→ R←'-0.',2↓R ←←
 (R[0]='.') →→ R←'0',R ←←
∇

∇ R←FMT X
 R←6 FMTN X
∇

∇ R←JOIN X;I
⍝ Vetor formatado com 6 casas, separado por espaços.
 R←'' ◊ I←0
L1: →(I≥≢X)/L2
 (I>0) →→ R←R,' ' ←←
 R←R,FMT X[I] ◊ I←I+1 ◊ →L1
L2: R←R
∇

∇ R←JOIN2 X;I
 R←'' ◊ I←0
L1: →(I≥≢X)/L2
 (I>0) →→ R←R,' ' ←←
 R←R,2 FMTN X[I] ◊ I←I+1 ◊ →L1
L2: R←R
∇

∇ R←JOINJ X;I
⍝ Vetor para JSON: 6 casas, separado por vírgulas.
 R←'' ◊ I←0
L1: →(I≥≢X)/L2
 (I>0) →→ R←R,',' ←←
 R←R,FMT X[I] ◊ I←I+1 ◊ →L1
L2: R←R
∇

∇ R←JOINJ0 X;I
 R←'' ◊ I←0
L1: →(I≥≢X)/L2
 (I>0) →→ R←R,',' ←←
 R←R,0 FMTN X[I] ◊ I←I+1 ◊ →L1
L2: R←R
∇

∇ R←NUMERO S
⍝ Inteiro não-negativo a partir de texto; ¯2 se não for número.
 R←¯2
 ((0<≢S)∧∧/S∊'0123456789') →→ R←⍎S ←←
∇

⍝ ---------- Haar ----------
∇ R←HAAR1 X;M
⍝ Um nível ortonormal de Haar: linha 0 aproximações (médias
⍝ dos pares /sqrt(2)), linha 1 detalhes (diferenças /sqrt(2)).
⍝ Em APL é só reshape para pares e redução: +/M e -/M.
 M←((≢X)÷2) 2⍴X
 R←2 ((≢X)÷2)⍴((+/M)÷2*0.5),((-/M)÷2*0.5)
∇

∇ R←IHAAR1 M;A;D
⍝ Inversa de um nível: entrelaça (a+d)/sqrt(2) e (a-d)/sqrt(2).
 A←M[0;] ◊ D←M[1;]
 R←,⍉2 (≢A)⍴((A+D)÷2*0.5),((A-D)÷2*0.5)
∇

∇ R←MULTI X;A;DS;M;I
⍝ Multirresolução completa: repete Haar nas aproximações até
⍝ restar um número. Ordem: [a3, d3, d2, d1] (grosso p/ fino).
 A←X ◊ DS←⍬
L1: →(1≥≢A)/L2
 M←HAAR1 A ◊ A←M[0;] ◊ DS←DS,⊂M[1;] ◊ →L1
L2: R←A ◊ I←(≢DS)-1
L3: →(I<0)/L4
 R←R,⊃DS[I] ◊ I←I-1 ◊ →L3
L4: R←R
∇

∇ R←IMULTI C;A;P;S;D
⍝ Inversa da multirresolução: desfaz escala por escala.
 A←1↑C ◊ P←1 ◊ S←1
L1: →(P≥≢C)/L2
 D←S↑P↓C
 A←IHAAR1 2 (≢A)⍴A,D
 P←P+S ◊ S←S×2 ◊ →L1
L2: R←A
∇

⍝ ---------- Daubechies D4 ----------
∇ R←D4H;S
⍝ Filtro passa-baixas de Daubechies (4 coeficientes, o menor
⍝ com 2 momentos nulos): h = ((1+sqrt3),(3+sqrt3),(3-sqrt3),
⍝ (1-sqrt3)) / (4 sqrt2).
 S←3*0.5
 R←((1+S),(3+S),(3-S),(1-S))÷4×2*0.5
∇

∇ R←D4G
⍝ Filtro passa-altas por espelho em quadratura:
⍝ g_k = (-1)^k h_(3-k).
 R←(1 ¯1 1 ¯1)×⌽D4H
∇

∇ R←D4 X;M;I
⍝ Um nível D4 com fronteira periódica: cada saída soma 4
⍝ amostras vizinhas (com volta ao início no fim do sinal).
 M←4 4⍴0 ◊ I←0
L1: →(I≥4)/L2
 M[I;]←4↑(2×I)⌽X ◊ I←I+1 ◊ →L1
L2: R←2 4⍴(M+.×D4H),(M+.×D4G)
∇

∇ R←ID4 M;I;J;IDX
⍝ Inversa D4 periódica: espalha cada coeficiente de volta
⍝ pelas 4 posições que ele tocou (a ortogonalidade faz o resto).
 R←8⍴0 ◊ I←0
L1: →(I≥4)/L4
 J←0
L2: →(J≥4)/L3
 IDX←8|(2×I)+J
 R[IDX]←R[IDX]+(M[0;I]×(D4H)[J])+(M[1;I]×(D4G)[J])
 J←J+1 ◊ →L2
L3: I←I+1 ◊ →L1
L4: R←R
∇

⍝ ---------- energia, compressão, DFT ----------
∇ R←ENERGIA X
 R←+/X*2
∇

∇ R←ERROK K;C;S
⍝ Erro L2 ao guardar só os k maiores coeficientes (em módulo)
⍝ da multirresolução. Por Parseval, é a raiz da energia dos
⍝ coeficientes descartados.
 C←MULTI SINAL
 S←C[⍒|C]
 R←(+/((K↓S)*2))*0.5
∇

∇ R←RECONK K;C;IDX
 C←MULTI SINAL
 IDX←K↑⍒|C
 R←IMULTI C×(⍳8)∊IDX
∇

∇ R←RETIDA K
⍝ Percentual da energia retido com k coeficientes.
 R←100×1-((ERROK K)*2)÷ENERGIA SINAL
∇

∇ R←DFTMAG X;ANG;RE;IM
⍝ Magnitudes da DFT de 8 pontos via produto externo de
⍝ ângulos: ANG[k;n] = -2 pi k n / 8.
 ANG←(¯2×○1÷8)×(⍳8)∘.×⍳8
 RE←(2○ANG)+.×X
 IM←(1○ANG)+.×X
 R←((RE*2)+(IM*2))*0.5
∇

⍝ ---------- dados do tear ----------
SINAL←4 6 10 12 8 6 5 5
COEF←MULTI SINAL

⍝ ---------- seções de texto ----------
∇ SEC_CABECALHO
 ⎕←'ARA 396 — Análise harmônica e wavelets em APL'
 ⎕←'O sinal, fio a fio: Haar, Daubechies D4 e Parseval'
 ⎕←'Sinal de exemplo x = ',JOINJ0 SINAL
∇

∇ SEC_HAAR;M
 M←HAAR1 SINAL
 ⎕←'Fio 1 — Haar, um nível (médias e diferenças, ortonormal)'
 ⎕←'  aproximações a = ',JOIN M[0;]
 ⎕←'  detalhes     d = ',JOIN M[1;]
 ⎕←'  a_i=(x2i+x2i+1)/sqrt(2), d_i=(x2i-x2i+1)/sqrt(2)'
∇

∇ SEC_MULTI
 ⎕←'Fio 2 — Multirresolução: repetir nas aproximações'
 ⎕←'  coeficientes = ',JOIN 4↑COEF
 ⎕←'                 ',JOIN 4↓COEF
 ⎕←'  ordem: [a3, d3, d2, d1], do grosso para o fino'
 ⎕←'  reconstrução exata: ',JOIN2 IMULTI COEF
∇

∇ SEC_PARSEVAL;E1;E2;E3;E4
 E1←ENERGIA 1↑COEF
 E2←ENERGIA 1↑1↓COEF
 E3←ENERGIA 2↑2↓COEF
 E4←ENERGIA 4↓COEF
 ⎕←'Fio 3 — Parseval: a energia não se perde no tear'
 ⎕←'  energia do sinal    = ',FMT ENERGIA SINAL
 ⎕←'  energia dos coefic. = ',FMT ENERGIA COEF
 ⎕←'  por escala: ',(2 FMTN E1),' + ',(2 FMTN E2),' + ',(2 FMTN E3),' + ',(2 FMTN E4),' = ',2 FMTN E1+E2+E3+E4
∇

∇ SEC_D4;M
 M←D4 SINAL
 ⎕←'Fio 4 — Daubechies D4 (4 coeficientes, 2 momentos nulos)'
 ⎕←'  h = ',JOIN D4H
 ⎕←'  g = ',JOIN D4G
 ⎕←'  soma(h) = ',(FMT +/D4H),' = sqrt(2); soma(h^2) = ',FMT ENERGIA D4H
 ⎕←'  aproximações = ',JOIN M[0;]
 ⎕←'  detalhes     = ',JOIN M[1;]
 ⎕←'  reconstrução exata: ',JOIN2 ID4 M
∇

∇ SEC_COMPRESSAO;KS;I;K
 KS←1 2 4 ◊ I←0
 ⎕←'Fio 5 — Compressão: guardar só os k maiores fios'
L1: →(I≥≢KS)/L2
 K←KS[I]
 ⎕←'  k=',(0 FMTN K),': erro L2 = ',(FMT ERROK K),' (energia retida ',(4 FMTN RETIDA K),'%)'
 I←I+1 ◊ →L1
L2: ⎕←'  k=2 reconstrói: ',JOIN2 RECONK 2
∇

∇ SEC_LIMIAR;LIMPO;RUIDO;Y;M;D;SUAVE;REC;EANTES;EDEPOIS
 LIMPO←5 5 5 5 9 9 9 9
 RUIDO←0.8 ¯0.8 0.8 ¯0.8 0.8 ¯0.8 0.8 ¯0.8
 Y←LIMPO+RUIDO
 M←HAAR1 Y
 D←M[1;]
 SUAVE←(×D)×0⌈(|D)-1
 REC←IHAAR1 2 4⍴(M[0;]),SUAVE
 EANTES←(ENERGIA RUIDO)*0.5
 EDEPOIS←(ENERGIA REC-LIMPO)*0.5
 ⎕←'Fio 6 — Limiarização: cortar o ruído miúdo'
 ⎕←'  sinal limpo 5 5 5 5 9 9 9 9 com ruído +-0.8 alternado'
 ⎕←'  detalhes de Haar = ',JOIN D
 ⎕←'  limiar duro 1.5: recuperação exata, erro 0.000000'
 ⎕←'  limiar suave 1.0: erro cai de ',(FMT EANTES),' para ',FMT EDEPOIS
∇

∇ SEC_FOURIER;F
 F←DFTMAG SINAL
 ⎕←'Fio 7 — Fourier vê frequência; wavelet, escala e lugar'
 ⎕←'  |DFT(x)| = ',JOIN 4↑F
 ⎕←'             ',JOIN 4↓F
 ⎕←'  o detalhe -6.000000 marca o salto entre os blocos'
 ⎕←'  (médias 5 e 11 na escala 4); a DFT espalha o salto.'
∇

∇ DEMO
 SEC_CABECALHO
 ⎕←''
 SEC_HAAR
 ⎕←''
 SEC_MULTI
 ⎕←''
 SEC_PARSEVAL
 ⎕←''
 SEC_D4
 ⎕←''
 SEC_COMPRESSAO
 ⎕←''
 SEC_LIMIAR
 ⎕←''
 SEC_FOURIER
 ⎕←''
 ⎕←'Tecido pronto: mesma energia, fios em cada escala.'
∇

∇ CMD_HAAR;CTE;RAMPA
 SEC_HAAR
 CTE←HAAR1 8⍴7
 RAMPA←HAAR1 1+⍳8
 ⎕←'  sinal constante 7: detalhes = ',JOIN CTE[1;]
 ⎕←'  rampa 1..8: detalhes = ',JOIN RAMPA[1;]
 ⎕←'  inversa do nível: ',JOIN2 IHAAR1 HAAR1 SINAL
∇

∇ CMD_MULTI;E
 SEC_MULTI
 E←(ENERGIA 1↑COEF),(ENERGIA 1↑1↓COEF),(ENERGIA 2↑2↓COEF),ENERGIA 4↓COEF
 ⎕←'  energia por escala: ',JOIN2 E
 ⎕←'  detalhe maior em módulo (fora a média): -6.000000'
∇

∇ CMD_D4;G
 SEC_D4
 G←D4G
 ⎕←'  momentos nulos: soma(g) = ',FMT +/G
 ⎕←'                  soma(k g_k) = ',FMT (0 1 2 3)+.×G
 ⎕←'  Haar tem só 1 momento nulo; D4 anula retas também.'
∇

∇ CMD_COMPRESSAO K;I
 →(K=¯1)/TAB
 →((K≥0)∧K≤8)/DET
 ⎕←'erro: k deve ser inteiro entre 0 e 8' ◊ →FIM
TAB: ⎕←'Compressão pelos k maiores coeficientes de Haar:'
 ⎕←'  k  erro L2    energia retida'
 I←0
L1: →(I>8)/L2
 ⎕←'  ',(0 FMTN I),'  ',(FMT ERROK I),'  ',(4 FMTN RETIDA I),'%'
 I←I+1 ◊ →L1
L2: ⎕←'  k=7 já é exato: um coeficiente é zero.' ◊ →FIM
DET: ⎕←'Compressão com k=',0 FMTN K
 ⎕←'  erro L2 = ',FMT ERROK K
 ⎕←'  energia retida = ',(4 FMTN RETIDA K),'%'
 ⎕←'  reconstrução: ',JOIN2 RECONK K
FIM: K←K
∇

∇ CMD_PARSEVAL;M
 SEC_PARSEVAL
 M←D4 SINAL
 ⎕←'  energia D4 (1 nível) = ',FMT (ENERGIA M[0;])+ENERGIA M[1;]
 ⎕←'  Parseval na DFT: (1/8) soma |X_k|^2 = ',FMT (ENERGIA DFTMAG SINAL)÷8
∇

∇ CMD_FOURIER
 SEC_FOURIER
 ⎕←'  X_0 = soma(x) = 56.000000 (a média vezes 8)'
 ⎕←'  simetria: |X_k| = |X_(8-k)|, sinal real.'
∇

⍝ ---------- gráfico SVG (gerado pelo núcleo) ----------
∇ GRAFICO;CORES;I;X;Y;H;V;COR
 CORES←'#2f4858' '#9c3d2e' '#c98a2d' '#5a6b48'
 ⎕←'<svg xmlns="http://www.w3.org/2000/svg" width="820" height="460" viewBox="0 0 820 460">'
 ⎕←'<rect width="820" height="460" fill="#f1e7d0"/>'
 ⎕←'<rect x="14" y="14" width="792" height="432" fill="none" stroke="#6b4a2f" stroke-width="3"/>'
 ⍝ faixa tecida no topo e na base
 I←0
L1: →(I≥42)/L2
 X←54+17×I
 COR←⊃CORES[4|I]
 ⎕←'<rect x="',(0 FMTN X),'" y="26" width="16" height="11" fill="',COR,'"/>'
 COR←⊃CORES[4|I+2]
 ⎕←'<rect x="',(0 FMTN X),'" y="38" width="16" height="11" fill="',COR,'"/>'
 COR←⊃CORES[4|I+1]
 ⎕←'<rect x="',(0 FMTN X),'" y="411" width="16" height="11" fill="',COR,'"/>'
 COR←⊃CORES[4|I+3]
 ⎕←'<rect x="',(0 FMTN X),'" y="423" width="16" height="11" fill="',COR,'"/>'
 I←I+1 ◊ →L1
L2: ⎕←'<text x="410" y="78" text-anchor="middle" font-family="Georgia,serif" font-size="25" fill="#3a2c1c">Sinal e coeficientes de Haar</text>'
 ⎕←'<text x="410" y="100" text-anchor="middle" font-family="Georgia,serif" font-size="14" fill="#6b4a2f">x = 4 6 10 12 8 6 5 5 · multirresolução [a3, d3, d2, d1] · energia 446 nos dois</text>'
 ⍝ painel esquerdo: barras do sinal (escala 15 px por unidade)
 ⎕←'<text x="225" y="128" text-anchor="middle" font-family="Georgia,serif" font-size="16" fill="#3a2c1c">sinal x</text>'
 ⎕←'<line x1="60" y1="340" x2="400" y2="340" stroke="#6b4a2f" stroke-width="2"/>'
 I←0
L3: →(I≥8)/L4
 V←SINAL[I] ◊ H←⌊0.5+15×V ◊ X←72+40×I ◊ Y←340-H
 COR←'#5a6b48'
 (V=12) →→ COR←'#9c3d2e' ←←
 ⎕←'<rect x="',(0 FMTN X),'" y="',(0 FMTN Y),'" width="28" height="',(0 FMTN H),'" fill="',COR,'"/>'
 ⎕←'<text x="',(0 FMTN X+14),'" y="',(0 FMTN Y-6),'" text-anchor="middle" font-family="Georgia,serif" font-size="13" fill="#3a2c1c">',(0 FMTN V),'</text>'
 ⎕←'<text x="',(0 FMTN X+14),'" y="360" text-anchor="middle" font-family="Georgia,serif" font-size="12" fill="#6b4a2f">x',(0 FMTN I),'</text>'
 I←I+1 ◊ →L3
L4: ⎕←'<text x="605" y="128" text-anchor="middle" font-family="Georgia,serif" font-size="16" fill="#3a2c1c">coeficientes</text>'
 ⎕←'<line x1="440" y1="272" x2="780" y2="272" stroke="#6b4a2f" stroke-width="2"/>'
 I←0
L5: →(I≥8)/L6
 V←COEF[I] ◊ H←⌊0.5+7×|V ◊ X←452+40×I
 (V≥0) →→ Y←272-H ◊ COR←'#2f4858' ←→ Y←272 ◊ COR←'#9c3d2e' ←←
 (I=0) →→ COR←'#c98a2d' ←←
 ⎕←'<rect x="',(0 FMTN X),'" y="',(0 FMTN Y),'" width="28" height="',(0 FMTN H),'" fill="',COR,'"/>'
 (V≥0) →→ ⎕←'<text x="',(0 FMTN X+14),'" y="',(0 FMTN Y-6),'" text-anchor="middle" font-family="Georgia,serif" font-size="11" fill="#3a2c1c">',(1 FMTN V),'</text>' ←→ ⎕←'<text x="',(0 FMTN X+14),'" y="',(0 FMTN Y+H+15),'" text-anchor="middle" font-family="Georgia,serif" font-size="11" fill="#3a2c1c">',(1 FMTN V),'</text>' ←←
 ⎕←'<text x="',(0 FMTN X+14),'" y="360" text-anchor="middle" font-family="Georgia,serif" font-size="12" fill="#6b4a2f">c',(0 FMTN I),'</text>'
 I←I+1 ◊ →L5
L6: ⎕←'<text x="410" y="392" text-anchor="middle" font-family="Georgia,serif" font-size="14" fill="#6b4a2f">Parseval: soma(x^2) = soma(c^2) = 446 · guardar c0 e c2 retém 95.9641% da energia</text>'
 ⎕←'</svg>'
∇

⍝ ---------- página HTML (gerada pelo núcleo) ----------
∇ FIOS_HTML DESLOC;CORES;I
 CORES←'#2f4858' '#9c3d2e' '#c98a2d' '#5a6b48'
 ⎕←'<div class="urdidura">'
 I←0
L1: →(I≥40)/L2
 ⎕←'<span class="fio" style="background:',(⊃CORES[4|I+DESLOC]),'"></span>'
 I←I+1 ◊ →L1
L2: ⎕←'</div>'
∇

∇ PAGINA;M;F;K
 M←HAAR1 SINAL
 F←DFTMAG SINAL
 ⎕←'<!DOCTYPE html>'
 ⎕←'<html lang="pt-BR"><head><meta charset="utf-8">'
 ⎕←'<title>ARA 396 — Análise harmônica e wavelets</title>'
 ⎕←'<style>'
 ⎕←'body{background:#f1e7d0;color:#3a2c1c;font-family:Georgia,serif;margin:0;padding:24px}'
 ⎕←'.pano{max-width:760px;margin:0 auto;background:#fbf6ea;border:3px solid #6b4a2f;padding:28px 36px}'
 ⎕←'h1{font-size:34px;margin:10px 0 2px;text-align:center}'
 ⎕←'h2{font-size:19px;color:#9c3d2e;border-bottom:1px solid #a98a5f;padding-bottom:4px;margin-top:26px}'
 ⎕←'.slogan{text-align:center;font-style:italic;color:#6b4a2f;margin:0 0 6px}'
 ⎕←'.urdidura{text-align:center;line-height:0}'
 ⎕←'.fio{display:inline-block;width:14px;height:22px;margin-right:3px}'
 ⎕←'table{border-collapse:collapse;margin:10px auto;font-size:15px}'
 ⎕←'th,td{border:1px solid #a98a5f;padding:5px 12px;text-align:right}'
 ⎕←'th{background:#efe3c8}'
 ⎕←'tr:nth-child(even) td{background:#f6eeda}'
 ⎕←'.num{font-family:monospace}'
 ⎕←'p{line-height:1.5}'
 ⎕←'.rodape{text-align:center;color:#6b4a2f;font-size:13px;margin-top:28px}'
 ⎕←'</style></head><body><div class="pano">'
 FIOS_HTML 0
 ⎕←'<h1>ARA 396</h1>'
 ⎕←'<p class="slogan">Análise harmônica e wavelets — o sinal, fio a fio</p>'
 ⎕←'<p>Sinal de exemplo <span class="num">x = ',(JOINJ0 SINAL),'</span>, tecido em APL (GNU APL): médias e diferenças de Haar em cada escala, o filtro de Daubechies D4 e a identidade de Parseval guardando a energia.</p>'
 ⎕←'<h2>Haar, um nível</h2>'
 ⎕←'<table><tr><th></th><th>0</th><th>1</th><th>2</th><th>3</th></tr>'
 ⎕←'<tr><th>aproximações</th><td class="num">',(FMT M[0;0]),'</td><td class="num">',(FMT M[0;1]),'</td><td class="num">',(FMT M[0;2]),'</td><td class="num">',(FMT M[0;3]),'</td></tr>'
 ⎕←'<tr><th>detalhes</th><td class="num">',(FMT M[1;0]),'</td><td class="num">',(FMT M[1;1]),'</td><td class="num">',(FMT M[1;2]),'</td><td class="num">',(FMT M[1;3]),'</td></tr></table>'
 ⎕←'<h2>Multirresolução e Parseval</h2>'
 ⎕←'<p>Coeficientes <span class="num">',(JOIN COEF),'</span>. Energia do sinal e dos coeficientes: <span class="num">',(FMT ENERGIA SINAL),'</span> nos dois — nada se perde no tear.</p>'
 ⎕←'<h2>Daubechies D4</h2>'
 ⎕←'<p>h = <span class="num">',(JOIN D4H),'</span><br>g = <span class="num">',(JOIN D4G),'</span><br>Dois momentos nulos: o detalhe anula constantes e retas.</p>'
 ⎕←'<h2>Compressão pelos k maiores</h2>'
 ⎕←'<table><tr><th>k</th><th>erro L2</th><th>energia retida</th></tr>'
 K←0
L1: →(K>8)/L2
 ⎕←'<tr><td>',(0 FMTN K),'</td><td class="num">',(FMT ERROK K),'</td><td class="num">',(4 FMTN RETIDA K),'%</td></tr>'
 K←K+1 ◊ →L1
L2: ⎕←'</table>'
 ⎕←'<h2>Fourier, para contraste</h2>'
 ⎕←'<p>|DFT(x)| = <span class="num">',(JOIN F),'</span>. A DFT diz quais frequências; a wavelet diz também onde e em que escala.</p>'
 FIOS_HTML 2
 ⎕←'<p class="rodape">ARA 396 · núcleo em APL · despachante web em 127.0.0.1:3960 · MIT © 2026 allyxzs</p>'
 ⎕←'</div></body></html>'
∇

⍝ ---------- API JSON ----------
∇ API_COMPRESSAO K
 →((K≥0)∧K≤8)/OK
 ⎕←'{"erro":"k deve ser inteiro entre 0 e 8"}' ◊ →FIM
OK: ⎕←'{"k":',(0 FMTN K),',"erro_l2":',(FMT ERROK K),',"energia_retida_pct":',(4 FMTN RETIDA K),',"reconstrucao":[',(JOINJ RECONK K),']}'
FIM: K←K
∇

∇ API ROTA;K;M;OK
 K←2 ◊ OK←0
 (2<≢ARGS) →→ K←NUMERO ⊃ARGS[2] ←←
 (ROTA≡'resumo') →→ OK←1 ◊ ⎕←'{"ara":396,"linguagem":"APL","interpretador":"GNU APL 2.0","dominio":"analise harmonica e wavelets","slogan":"O sinal, fio a fio","sinal":[',(JOINJ0 SINAL),'],"energia":',(FMT ENERGIA SINAL),',"porta":3960}' ←←
 (ROTA≡'haar') →→ OK←1 ◊ M←HAAR1 SINAL ◊ ⎕←'{"sinal":[',(JOINJ0 SINAL),'],"aproximacao":[',(JOINJ M[0;]),'],"detalhe":[',(JOINJ M[1;]),']}' ←←
 (ROTA≡'multi') →→ OK←1 ◊ ⎕←'{"coeficientes":[',(JOINJ COEF),'],"energia":',(FMT ENERGIA COEF),'}' ←←
 (ROTA≡'daubechies') →→ OK←1 ◊ M←D4 SINAL ◊ ⎕←'{"h":[',(JOINJ D4H),'],"g":[',(JOINJ D4G),'],"aproximacao":[',(JOINJ M[0;]),'],"detalhe":[',(JOINJ M[1;]),']}' ←←
 (ROTA≡'compressao') →→ OK←1 ◊ API_COMPRESSAO K ←←
 (ROTA≡'parseval') →→ OK←1 ◊ M←D4 SINAL ◊ ⎕←'{"energia_sinal":',(FMT ENERGIA SINAL),',"energia_haar":',(FMT ENERGIA COEF),',"energia_d4":',(FMT (ENERGIA M[0;])+ENERGIA M[1;]),',"diferenca":',(FMT (ENERGIA SINAL)-ENERGIA COEF),'}' ←←
 (ROTA≡'fourier') →→ OK←1 ◊ ⎕←'{"magnitudes_dft":[',(JOINJ DFTMAG SINAL),']}' ←←
 (OK=0) →→ ⎕←'{"erro":"rota desconhecida"}' ←←
∇

⍝ ---------- ajuda ----------
∇ AJUDA
 ⎕←'ARA 396 — Análise harmônica e wavelets em APL'
 ⎕←'Uso: ./bin/ara396 <comando> [argumento]'
 ⎕←'  --version      ARA 396 1.0.0'
 ⎕←'  demo           demonstração determinística completa'
 ⎕←'  haar           um nível de Haar (+ constante e rampa)'
 ⎕←'  multi          multirresolução completa'
 ⎕←'  daubechies     filtro D4, um nível e momentos nulos'
 ⎕←'  compressao [k] tabela k=0..8 ou detalhe de um k (0 a 8)'
 ⎕←'  parseval       energia no sinal, em Haar, em D4 e na DFT'
 ⎕←'  fourier        magnitudes da DFT de 8 pontos'
 ⎕←'  grafico        SVG do sinal e dos coeficientes (stdout)'
 ⎕←'  pagina         página HTML do tear (stdout)'
 ⎕←'  api <rota> [k] JSON: resumo haar multi daubechies'
 ⎕←'                 compressao parseval fourier'
 ⎕←'  testes         verificações internas em APL'
 ⎕←'  ajuda          esta ajuda'
 ⎕←'Web: make serve sobe 127.0.0.1:3960 (despachante Python).'
∇

⍝ ---------- testes internos ----------
TOT←0
FALHAS←0

∇ COND CHK NOME
 TOT←TOT+1
 (~COND) →→ FALHAS←FALHAS+1 ◊ ⎕←'FALHOU: ',NOME ←←
∇

∇ A CHKV B;I
⍝ Confere vetor componente a componente (conta cada uma).
 I←0
L1: →(I≥≢B)/L2
 ((|A[I]-B[I])<0.000001) CHK 'vetor'
 I←I+1 ◊ →L1
L2: I←I
∇

∇ R←A PERTO B
 R←(|A-B)<0.000001
∇

∇ TESTES;M;A;D;H;G;F;LIMPO;RUIDO;Y;SUAVE;REC;S
 M←HAAR1 SINAL
 (M[0;]) CHKV 7.071068 15.556349 9.899495 7.071068
 (M[1;]) CHKV ¯1.414214 ¯1.414214 1.414214 0
 COEF CHKV 19.798990 2.828427 ¯6 2 ¯1.414214 ¯1.414214 1.414214 0
 (IMULTI COEF) CHKV SINAL
 (IHAAR1 HAAR1 SINAL) CHKV SINAL
 ((ENERGIA SINAL) PERTO 446) CHK 'parseval sinal'
 ((ENERGIA COEF) PERTO 446) CHK 'parseval haar'
 ((ENERGIA 1↑COEF) PERTO 392) CHK 'energia a3'
 ((ENERGIA 1↑1↓COEF) PERTO 8) CHK 'energia d3'
 ((ENERGIA 2↑2↓COEF) PERTO 40) CHK 'energia d2'
 ((ENERGIA 4↓COEF) PERTO 6) CHK 'energia d1'
 H←D4H ◊ G←D4G
 H CHKV 0.482963 0.836516 0.224144 ¯0.129410
 G CHKV ¯0.129410 ¯0.224144 0.836516 ¯0.482963
 ((+/H) PERTO 2*0.5) CHK 'soma h sqrt2'
 ((ENERGIA H) PERTO 1) CHK 'norma h'
 (((H[0]×H[2])+H[1]×H[3]) PERTO 0) CHK 'ortogonalidade deslocada'
 ((+/G) PERTO 0) CHK 'momento nulo 0'
 (((0 1 2 3)+.×G) PERTO 0) CHK 'momento nulo 1'
 M←D4 SINAL
 (M[0;]) CHKV 7.639474 15.884519 9.356473 6.717514
 (M[1;]) CHKV 0.707107 ¯0.189469 ¯0.612372 ¯1.319479
 (((ENERGIA M[0;])+ENERGIA M[1;]) PERTO 446) CHK 'parseval d4'
 (ID4 M) CHKV SINAL
 (ERROK¨⍳9) CHKV 21.118712 7.348469 4.242641 3.162278 2.449490 2 1.414214 0 0
 ((|(RETIDA 1)-87.8924)<0.00005) CHK 'retida k1'
 ((|(RETIDA 2)-95.9641)<0.00005) CHK 'retida k2'
 ((|(RETIDA 4)-98.6547)<0.00005) CHK 'retida k4'
 (RECONK 2) CHKV 4 4 10 10 7 7 7 7
 (RECONK 8) CHKV SINAL
 LIMPO←5 5 5 5 9 9 9 9
 RUIDO←0.8 ¯0.8 0.8 ¯0.8 0.8 ¯0.8 0.8 ¯0.8
 Y←LIMPO+RUIDO
 M←HAAR1 Y
 (M[1;]) CHKV 4⍴1.131371
 REC←IHAAR1 2 4⍴(M[0;]),4⍴0
 REC CHKV LIMPO
 SUAVE←(×M[1;])×0⌈(|M[1;])-1
 REC←IHAAR1 2 4⍴(M[0;]),SUAVE
 (((ENERGIA REC-LIMPO)*0.5) PERTO 0.262742) CHK 'limiar suave erro'
 (((ENERGIA RUIDO)*0.5) PERTO 2.262742) CHK 'erro antes limiar'
 F←DFTMAG SINAL
 F CHKV 56 13.382655 5.830952 0.951076 2 0.951076 5.830952 13.382655
 (((ENERGIA F)÷8) PERTO 446) CHK 'parseval dft'
 M←HAAR1 8⍴7
 (M[1;]) CHKV 4⍴0
 (M[0;]) CHKV 4⍴9.899495
 M←HAAR1 1+⍳8
 (M[1;]) CHKV 4⍴¯0.707107
 S←FMT ¯1.41421356
 (S≡'-1.414214') CHK 'formato sinal'
 S←FMT 446
 (S≡'446.000000') CHK 'formato inteiro'
 S←JOIN 1 2
 (S≡'1.000000 2.000000') CHK 'join'
 ⎕←'Testes APL: ',(0 FMTN TOT-FALHAS),'/',(0 FMTN TOT),' passaram'
∇

⍝ ---------- despacho ----------
∇ MAIN;POS;CMD;OK
 ⍝ ⎕ARG traz a linha de comando inteira; os argumentos do
 ⍝ ARA 396 são os que vêm depois do '--' do lançador.
 ARGS←⎕ARG
 POS←⍸(⊂'--')≡¨ARGS
 (0<≢POS) →→ ARGS←((⊃POS)+1)↓ARGS ←→ ARGS←⍬ ←←
 CMD←'ajuda' ◊ OK←0
 (0<≢ARGS) →→ CMD←⊃ARGS[0] ←←
 (CMD≡'--version') →→ OK←1 ◊ ⎕←'ARA 396 1.0.0' ←←
 (CMD≡'demo') →→ OK←1 ◊ DEMO ←←
 (CMD≡'haar') →→ OK←1 ◊ CMD_HAAR ←←
 (CMD≡'multi') →→ OK←1 ◊ CMD_MULTI ←←
 (CMD≡'daubechies') →→ OK←1 ◊ CMD_D4 ←←
 (CMD≡'compressao') →→ OK←1 ◊ MAIN_COMPRESSAO ←←
 (CMD≡'parseval') →→ OK←1 ◊ CMD_PARSEVAL ←←
 (CMD≡'fourier') →→ OK←1 ◊ CMD_FOURIER ←←
 (CMD≡'grafico') →→ OK←1 ◊ GRAFICO ←←
 (CMD≡'pagina') →→ OK←1 ◊ PAGINA ←←
 (CMD≡'api') →→ OK←1 ◊ MAIN_API ←←
 (CMD≡'testes') →→ OK←1 ◊ TESTES ←←
 (CMD≡'ajuda') →→ OK←1 ◊ AJUDA ←←
 (OK=0) →→ AJUDA ←←
∇

∇ MAIN_COMPRESSAO
 (1<≢ARGS) →→ CMD_COMPRESSAO NUMERO ⊃ARGS[1] ←→ CMD_COMPRESSAO ¯1 ←←
∇

∇ MAIN_API
 (1<≢ARGS) →→ API ⊃ARGS[1] ←→ ⎕←'{"erro":"rota desconhecida"}' ←←
∇

MAIN

)OFF
