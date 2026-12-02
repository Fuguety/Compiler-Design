FLEX = flex
BISON = bison
CC = gcc
CFLAGS = -D_POSIX_C_SOURCE=200809L -Wall -Wextra -std=c11

BUILD_DIR = build
PARSER = $(BUILD_DIR)/minilang.tab.c
HEADER = $(BUILD_DIR)/minilang.tab.h
LEXER = $(BUILD_DIR)/lex.yy.c
EXECUTABLE = $(BUILD_DIR)/minilang

.PHONY: all test clean

all: $(EXECUTABLE)

$(PARSER) $(HEADER): src/minilang.y
	mkdir -p $(BUILD_DIR)
	$(BISON) -d -v -o $(PARSER) src/minilang.y
	cp $(BUILD_DIR)/minilang.output y.output

$(LEXER): src/minilang.l $(HEADER)
	$(FLEX) -o $(LEXER) src/minilang.l

$(EXECUTABLE): $(PARSER) $(LEXER)
	$(CC) $(CFLAGS) -I$(BUILD_DIR) -o $(EXECUTABLE) $(PARSER) $(LEXER)

test: $(EXECUTABLE)
	@$(EXECUTABLE) tests/constantes.min
	@$(EXECUTABLE) tests/programa_completo.min
	@! $(EXECUTABLE) tests/errores_sintacticos.min 2> $(BUILD_DIR)/errores_sintacticos.txt
	@grep -q 'MY-4K' $(BUILD_DIR)/errores_sintacticos.txt
	@! $(EXECUTABLE) tests/orden_incorrecto.min 2> $(BUILD_DIR)/orden_incorrecto.txt
	@grep -q 'MY-4K' $(BUILD_DIR)/orden_incorrecto.txt
	@! $(EXECUTABLE) tests/varios_errores.min 2> $(BUILD_DIR)/varios_errores.txt
	@grep -q '2 errores sintácticos' $(BUILD_DIR)/varios_errores.txt
	@! $(EXECUTABLE) tests/error_lexico.min 2> $(BUILD_DIR)/error_lexico.txt
	@grep -q 'ML-7Q' $(BUILD_DIR)/error_lexico.txt

clean:
	rm -rf $(BUILD_DIR) y.output
