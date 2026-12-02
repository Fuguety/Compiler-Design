miniLang: primera entrega (análisis léxico y sintáctico)

Integrantes del grupo: completar con los nombres y apellidos reales antes de entregar.

Requisitos de compilación: Flex, Bison, GCC y Make.
Desde este directorio:

    make
    make test
    build/minilang tests/programa_completo.min

El analizador recibe un fichero .min como único argumento. Muestra los
diagnósticos en stderr y devuelve 0 si no detecta errores léxicos ni
sintácticos; en caso contrario devuelve 1. Los errores sintácticos incluyen
la línea y terminan en [MY-4K]. Se intenta continuar tras una declaración
o instrucción incorrecta hasta el siguiente punto y coma.

src/minilang.l conserva las reglas léxicas de la práctica anterior y devuelve
los tokens al analizador de src/minilang.y. La gramática exige declaraciones
de constantes, después variables y finalmente instrucciones. Las tres
secciones pueden estar vacías. La precedencia se declara en minilang.y.

y.output es el informe de estados generado por Bison. make test ejecuta los
ficheros de tests/ y guarda los diagnósticos de los casos incorrectos en
build/. make clean borra los ficheros generados; make los regenera.

Esta entrega solo comprueba la sintaxis. Las comprobaciones de tipos,
declaraciones, inicialización y modificación de constantes corresponden a
la segunda entrega.

Se utilizó OpenAI Codex para adaptar el lexer, escribir la gramática y las
pruebas, y revisar la implementación. La solución se verificó compilando
con Flex/Bison/GCC, ejecutando make test y comprobando y.output. El grupo
debe revisar y comprender el código antes de la entrega.
