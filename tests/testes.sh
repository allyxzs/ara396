#!/bin/sh
# Testes de integração do ARA 396.
set -eu
cd "$(dirname "$0")/.."
falhas=0
total=0
conferir() {
    total=$((total + 1))
    if [ "$1" = "$2" ]; then
        :
    else
        falhas=$((falhas + 1))
        echo "FALHOU: $3 (esperado [$2], obtido [$1])"
    fi
}
contem() {
    total=$((total + 1))
    case "$1" in
        *"$2"*) : ;;
        *) falhas=$((falhas + 1)); echo "FALHOU: $3 não contém [$2]" ;;
    esac
}

conferir "$(./bin/ara396 --version)" "ARA 396 1.0.0" "versão"
demo=$(./bin/ara396 demo)
contem "$demo" "aproximações a = 7.071068 15.556349 9.899495 7.071068" "demo haar aprox"
contem "$demo" "detalhes     d = -1.414214 -1.414214 1.414214 0.000000" "demo haar detalhe"
contem "$demo" "coeficientes = 19.798990 2.828427 -6.000000 2.000000" "demo multi"
contem "$demo" "energia do sinal    = 446.000000" "demo parseval"
contem "$demo" "h = 0.482963 0.836516 0.224144 -0.129410" "demo d4 h"
contem "$demo" "k=1: erro L2 = 7.348469" "demo compressão k1"
contem "$demo" "k=2: erro L2 = 4.242641" "demo compressão k2"
contem "$demo" "k=4: erro L2 = 2.449490" "demo compressão k4"
contem "$demo" "limiar suave 1.0: erro cai de 2.262742 para 0.262742" "demo limiar"
contem "$demo" "|DFT(x)| = 56.000000 13.382655 5.830952 0.951076" "demo fourier"
contem "$(./bin/ara396 haar)" "rampa 1..8: detalhes = -0.707107" "haar rampa"
contem "$(./bin/ara396 multi)" "energia por escala: 392.00 8.00 40.00 6.00" "multi energia"
contem "$(./bin/ara396 daubechies)" "momentos nulos: soma(g) = 0.000000" "d4 momentos"
contem "$(./bin/ara396 compressao)" "k=7 já é exato" "compressão tabela"
contem "$(./bin/ara396 compressao 2)" "reconstrução: 4.00 4.00 10.00 10.00 7.00 7.00 7.00 7.00" "compressão k2"
contem "$(./bin/ara396 parseval)" "energia D4 (1 nível) = 446.000000" "parseval d4"
contem "$(./bin/ara396 fourier)" "X_0 = soma(x) = 56.000000" "fourier x0"
contem "$(./bin/ara396 api resumo)" '"linguagem":"APL"' "api resumo"
contem "$(./bin/ara396 api haar)" '"aproximacao":[7.071068,15.556349,9.899495,7.071068]' "api haar"
contem "$(./bin/ara396 api compressao 2)" '"erro_l2":4.242641' "api compressão"
contem "$(./bin/ara396 api parseval)" '"energia_sinal":446.000000' "api parseval"
contem "$(./bin/ara396 pagina)" "ARA 396" "página"
contem "$(./bin/ara396 ajuda)" "grafico" "ajuda"

# grafico.svg gerado pelo núcleo deve ser byte-idêntico ao versionado
mkdir -p build
./bin/ara396 grafico > build/grafico-teste.svg
total=$((total + 1))
if ! cmp -s build/grafico-teste.svg assets/grafico.svg; then
    falhas=$((falhas + 1)); echo "FALHOU: grafico.svg difere do gerado"
fi

# testes internos em APL
./bin/ara396 testes > build/testes-teste.txt
contem "$(cat build/testes-teste.txt)" "passaram" "testes APL"
total=$((total + 1))
if grep -q "FALHOU" build/testes-teste.txt; then
    falhas=$((falhas + 1)); echo "FALHOU: testes internos APL"
fi

echo "Integração: $((total - falhas))/$total passaram"
[ "$falhas" -eq 0 ]
