# Changelog

## 1.0.0 — 2026-12-13

- Primeira versão do ARA 396, agente de análise harmônica e wavelets
  em APL (GNU APL 2.0).
- Nota de transparência: o plano original era a linguagem K (ngn/k),
  mas o download do fonte foi bloqueado por uma checagem de segurança;
  o APL — inédito na família ARA — entrou como substituto, a confirmar
  antes da publicação.
- Transformada de Haar (um nível e multirresolução completa),
  Daubechies D4 com fronteira periódica, identidade de Parseval,
  compressão pelos k maiores coeficientes e limiarização
  (denoising) sobre o sinal de exemplo 4 6 10 12 8 6 5 5.
- DFT de 8 pontos para contraste tempo-frequência versus
  tempo-escala.
- CLI, página em estilo de tear de tecelagem artesanal e API JSON em
  127.0.0.1:3960.
- 134 verificações internas em APL e 27 testes de integração.
