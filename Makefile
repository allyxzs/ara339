SWIPL ?= swipl

test: build
	$(SWIPL) -q -s tests/test_ara339.pl -g "run_tests, halt(0)" -t "halt(1)"

build:
	$(SWIPL) -q -s src/main.pl -g halt -t halt
	$(SWIPL) -q -s tests/test_ara339.pl -g halt -t halt
	$(SWIPL) -q -s tools/gerar_svg.pl -g halt -t halt

demo: build
	./bin/ara339 demo

version: build
	./bin/ara339 --version

assets: build
	$(SWIPL) -q -s tools/gerar_svg.pl -g main -t halt
	python3 tools/make_gifs.py

clean:
	rm -rf src/compiled src/ara339/compiled tests/compiled tools/compiled

.PHONY: test build demo version assets clean
