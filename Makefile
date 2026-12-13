.PHONY: build test demo grafico serve clean

build:
	chmod +x bin/ara365
	./bin/ara365 --version

test: build
	./bin/ara365 test
	sh tests/testes.sh

demo: build
	./bin/ara365 demo

grafico: build
	./bin/ara365 grafico > assets/grafico.svg

serve: build
	./bin/ara365 serve

clean:
	rm -rf build
