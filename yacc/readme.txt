miniLang · Análisis léxico, sintáctico y semántico
Integrantes (nombres y apellidos): ______________________________________

Requisitos: Flex, Bison, GCC, GNU Make y grep. Desde yacc en Ubuntu:
    make
    make test
    build/minilang tests/circulo.min

Desde PowerShell en yacc, anteponer wsl.exe -d Ubuntu a cada orden.
El analizador acepta un fichero .min. Devuelve 0 y muestra Verificación: OK-ML
si es válido. En caso de error devuelve 1 y escribe los diagnósticos en stderr.
No ejecuta el programa. make test guarda los errores en build/. Las salidas
de la entrega están en salidas/. Bison genera el informe y.output.

La memoria describe las reglas, las pruebas y el uso de OpenAI Codex.
