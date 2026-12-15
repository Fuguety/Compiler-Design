# MiniLang

## Run

On Windows, install Node.js with npm and WSL with Ubuntu. In Ubuntu, run
`sudo apt update && sudo apt install build-essential flex bison grep coreutils`.
This supplies GCC, Make and the tools used by the existing Makefiles.

From the project root in TESS Studio, run `npm install` once. There are no
JavaScript dependencies. Use Execution Center or run these commands directly.

- `npm run run` builds the parser and checks `yacc/tests/programa_completo.min`. It reports 29 lines on success.
- `npm test` runs the lexer smoke test and parser suite.
- `npm run build` builds both programs.

To check another file after building, run `wsl.exe -d Ubuntu ./yacc/build/minilang path/to/file.min`.
