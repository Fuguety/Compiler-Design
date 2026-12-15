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
	$(BISON) -Werror=conflicts-sr,conflicts-rr -d -v -o $(PARSER) src/minilang.y
	cp $(BUILD_DIR)/minilang.output y.output

$(LEXER): src/minilang.l $(HEADER)
	$(FLEX) -o $(LEXER) src/minilang.l

$(EXECUTABLE): $(PARSER) $(LEXER)
	$(CC) $(CFLAGS) -I$(BUILD_DIR) -o $(EXECUTABLE) $(PARSER) $(LEXER)

test: $(EXECUTABLE)
	@$(EXECUTABLE) tests/constantes.min
	@$(EXECUTABLE) tests/programa_completo.min
	@$(EXECUTABLE) tests/programa_vacio.min
	@! $(EXECUTABLE) tests/vacio.min 2> $(BUILD_DIR)/vacio.txt
	@grep -q 'MY-4K' $(BUILD_DIR)/vacio.txt
	@! $(EXECUTABLE) tests/errores_sintacticos.min 2> $(BUILD_DIR)/errores_sintacticos.txt
	@grep -q 'MY-4K' $(BUILD_DIR)/errores_sintacticos.txt
	@! $(EXECUTABLE) tests/orden_incorrecto.min 2> $(BUILD_DIR)/orden_incorrecto.txt
	@grep -q 'MY-4K' $(BUILD_DIR)/orden_incorrecto.txt
	@! $(EXECUTABLE) tests/constante_expresion.min 2> $(BUILD_DIR)/constante_expresion.txt
	@grep -q 'MY-4K' $(BUILD_DIR)/constante_expresion.txt
	@! $(EXECUTABLE) tests/bloque_con_punto_y_coma.min 2> $(BUILD_DIR)/bloque_con_punto_y_coma.txt
	@grep -q 'MY-4K' $(BUILD_DIR)/bloque_con_punto_y_coma.txt
	@! $(EXECUTABLE) tests/cadena_como_expresion.min 2> $(BUILD_DIR)/cadena_como_expresion.txt
	@grep -q 'MY-4K' $(BUILD_DIR)/cadena_como_expresion.txt
	@! $(EXECUTABLE) tests/varios_errores.min 2> $(BUILD_DIR)/varios_errores.txt
	@grep -q '2 errores sintácticos' $(BUILD_DIR)/varios_errores.txt
	@! $(EXECUTABLE) tests/error_lexico.min 2> $(BUILD_DIR)/error_lexico.txt
	@grep -q 'ML-7Q' $(BUILD_DIR)/error_lexico.txt
	@! $(EXECUTABLE) tests/numero_mal_formado.min 2> $(BUILD_DIR)/numero_mal_formado.txt
	@grep -q 'ML-7Q' $(BUILD_DIR)/numero_mal_formado.txt
	@! $(EXECUTABLE) tests/comentario_sin_cerrar.min 2> $(BUILD_DIR)/comentario_sin_cerrar.txt
	@grep -q 'ML-7Q' $(BUILD_DIR)/comentario_sin_cerrar.txt
	@$(EXECUTABLE) tests/circulo.min
	@$(EXECUTABLE) tests/tipos_validos.min
	@! $(EXECUTABLE) tests/errores_enunciado.min 2> $(BUILD_DIR)/errores_enunciado.txt
	@grep -q '0 errores sintácticos, 0 errores léxicos y 6 errores semánticos' $(BUILD_DIR)/errores_enunciado.txt
	@! $(EXECUTABLE) tests/declaraciones.min 2> $(BUILD_DIR)/declaraciones.txt
	@grep -q '0 errores sintácticos, 0 errores léxicos y 9 errores semánticos' $(BUILD_DIR)/declaraciones.txt
	@! $(EXECUTABLE) tests/operadores.min 2> $(BUILD_DIR)/operadores.txt
	@grep -q '0 errores sintácticos, 0 errores léxicos y 20 errores semánticos' $(BUILD_DIR)/operadores.txt
	@! $(EXECUTABLE) tests/ramas.min 2> $(BUILD_DIR)/ramas.txt
	@grep -q '0 errores sintácticos, 0 errores léxicos y 2 errores semánticos' $(BUILD_DIR)/ramas.txt
	@grep -q 'LÍNEA 7.*sin inicializar' $(BUILD_DIR)/errores_enunciado.txt
	@grep -q 'LÍNEA 13.*condición' $(BUILD_DIR)/errores_enunciado.txt
	@grep -q 'LÍNEA 18.*condición' $(BUILD_DIR)/operadores.txt
	@echo 'Todas las pruebas léxicas, sintácticas y semánticas pasaron.'

clean:
	rm -rf $(BUILD_DIR) y.output
