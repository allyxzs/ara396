# Makefile do ARA 396 — Análise harmônica e wavelets em APL.

.PHONY: build test demo grafico serve clean

build:
	./bin/ara396 --version

test:
	sh tests/testes.sh

demo:
	./bin/ara396 demo

grafico:
	./bin/ara396 grafico > assets/grafico.svg

serve:
	python3 src/web.py 3960

clean:
	rm -rf build
