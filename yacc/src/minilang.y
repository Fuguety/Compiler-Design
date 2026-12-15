%code requires
{
    #include <stdbool.h>
}

%{
#include <stdbool.h>
#include <stdarg.h>
#include <string.h>
#include <stdio.h>
#include <stdlib.h>

extern FILE *yyin;
extern int acumula_saltos_ml;
extern int errores_lexicos;
extern int hay_entrada_ml;
extern int ultimo_fue_salto_ml;
int yylex(void);
void yyerror(const char *mensaje);

static int errores_sintacticos = 0;

enum Tipo { INVALIDO, ENTERO, DECIMAL, LOGICO };

struct registro_ambito_ml
{
    char *nombre;
    enum Tipo tipo;
    bool constante;
    bool inicializado;
    bool aviso_emitido;
    struct registro_ambito_ml *siguiente;
};

static struct registro_ambito_ml *tabla;
static size_t cantidad;
static int errores_semanticos;
static int usos_sin_inicializar;



static void error_semantico(int linea, const char *formato, ...)
{
    va_list argumentos;
    va_start(argumentos, formato);
    fprintf(stderr, "LÍNEA %d. ERROR SEMÁNTICO: ", linea);
    vfprintf(stderr, formato, argumentos);
    va_end(argumentos);
    fputc('\n', stderr);
    errores_semanticos++;
}



static struct registro_ambito_ml *buscar(const char *nombre)
{
    for (struct registro_ambito_ml *entrada = tabla; entrada; entrada = entrada->siguiente)
    {
        if (strcmp(entrada->nombre, nombre) == 0)
        {
            return entrada;
        }
    }
    return NULL;
}



static void *reservar(size_t bytes)
{
    void *memoria = malloc(bytes);
    if (!memoria)
    {
        perror("malloc");
        exit(EXIT_FAILURE);
    }
    return memoria;
}



static bool compatible(enum Tipo destino, enum Tipo origen, int linea)
{
    static const char *tipos[] = {"inválido", "int", "real", "bool"};
    if (origen == INVALIDO)
    {
        return false;
    }
    if (destino == origen || (destino == DECIMAL && origen == ENTERO))
    {
        return true;
    }
    error_semantico(linea, "no se puede asignar un valor %s a una variable %s",
                    tipos[origen], tipos[destino]);
    return false;
}



static void declarar(char *nombre, enum Tipo tipo, bool constante, enum Tipo inicial, int linea)
{
    if (buscar(nombre))
    {
        error_semantico(linea, "identificador '%s' ya declarado", nombre);
        free(nombre);
        return;
    }
    struct registro_ambito_ml *entrada = reservar(sizeof *entrada);
    entrada->nombre = nombre;
    entrada->aviso_emitido = false;
    entrada->tipo = tipo;
    entrada->constante = constante;
    entrada->inicializado = compatible(tipo, inicial, linea);
    entrada->siguiente = tabla;
    tabla = entrada;
    cantidad++;
}



static struct registro_ambito_ml *consultar(char *nombre, int linea)
{
    struct registro_ambito_ml *entrada = buscar(nombre);
    if (!entrada)
    {
        error_semantico(linea, "identificador '%s' no declarado", nombre);
    }
    free(nombre);
    return entrada;
}



static enum Tipo usar(char *nombre, int linea)
{
    struct registro_ambito_ml *entrada = consultar(nombre, linea);
    if (!entrada)
    {
        return INVALIDO;
    }
    if (!entrada->inicializado)
    {
        usos_sin_inicializar++;
    }
    if (!entrada->inicializado && !entrada->aviso_emitido)
    {
        error_semantico(linea, "variable '%s' utilizada sin inicializar", entrada->nombre);
        entrada->aviso_emitido = true;
    }
    return entrada->tipo;
}



static struct registro_ambito_ml *destino(char *nombre, int linea, bool lectura)
{
    struct registro_ambito_ml *entrada = consultar(nombre, linea);
    if (entrada && entrada->constante)
    {
        error_semantico(linea, "no se puede %s la constante '%s'",
                        lectura ? "leer sobre" : "modificar", entrada->nombre);
        return NULL;
    }
    return entrada;
}



static void asignar(char *nombre, int linea, enum Tipo tipo, bool lectura)
{
    struct registro_ambito_ml *entrada = destino(nombre, linea, lectura);
    if (entrada && (lectura || compatible(entrada->tipo, tipo, linea)))
    {
        entrada->inicializado = true;
    }
}



static void exigir(enum Tipo tipo, enum Tipo esperado, int linea, const char *mensaje)
{
    if (tipo != INVALIDO && tipo != esperado)
    {
        error_semantico(linea, "%s", mensaje);
    }
}



static void controlar(char *nombre, int linea, enum Tipo inicio)
{
    struct registro_ambito_ml *entrada = destino(nombre, linea, false);
    if (entrada)
    {
        exigir(entrada->tipo, ENTERO, linea, "la variable de control debe ser int");
        if (entrada->tipo == ENTERO && inicio == ENTERO)
        {
            entrada->inicializado = true;
        }
    }
}



/* Dentro de los bloques no se añaden declaraciones. El orden de la tabla es fijo. */
static bool *guardar(void)
{
    bool *estado = reservar((cantidad + 1) * sizeof *estado);
    size_t indice = 0;
    for (struct registro_ambito_ml *entrada = tabla; entrada; entrada = entrada->siguiente)
    {
        estado[indice++] = entrada->inicializado;
    }
    return estado;
}



static void restaurar(bool *estado, bool interseccion)
{
    size_t indice = 0;
    for (struct registro_ambito_ml *entrada = tabla; entrada; entrada = entrada->siguiente)
    {
        entrada->inicializado = estado[indice++] && (!interseccion || entrada->inicializado);
    }
    free(estado);
}



static enum Tipo unario(const char *operador, enum Tipo tipo, int linea)
{
    if (tipo != INVALIDO && ((tipo == LOGICO) != (strcmp(operador, "not") == 0)))
    {
        error_semantico(linea, "operando incompatible con '%s'", operador);
        return INVALIDO;
    }
    return tipo;
}



enum Operacion { ARITMETICA, DIVISION, ENTEROS, ORDEN, IGUALDAD, LOGICA };



static enum Tipo combinar(enum Tipo izquierda, enum Tipo derecha, enum Operacion operacion,
                          const char *operador, int linea)
{
    if (izquierda == INVALIDO || derecha == INVALIDO)
    {
        return INVALIDO;
    }
    bool numericos = izquierda != LOGICO && derecha != LOGICO;
    bool booleanos = izquierda == LOGICO && derecha == LOGICO;
    switch (operacion)
    {
        case ARITMETICA:
            if (numericos) return izquierda == DECIMAL || derecha == DECIMAL ? DECIMAL : ENTERO;
            break;
        case DIVISION:
            if (numericos) return DECIMAL;
            break;
        case ENTEROS:
            if (izquierda == ENTERO && derecha == ENTERO) return ENTERO;
            break;
        case ORDEN:
            if (numericos) return LOGICO;
            break;
        case IGUALDAD:
            if (numericos || booleanos) return LOGICO;
            break;
        case LOGICA:
            if (booleanos) return LOGICO;
            break;
    }
    error_semantico(linea, "operandos incompatibles con '%s'", operador);
    return INVALIDO;
}
%}

%locations
%union
{
    char *nombre;
    int tipo;
    bool *estado;
}

%token <nombre> ID
%type <tipo> expresion tipo valor_constante valor_asignado inicio_valor
%type <estado> condicion alternativa recorrido
%destructor { free($$); } <nombre> <estado>

%define parse.error verbose
%start raiz_programa_ml

%token PROGRAM VAR CONST INT REAL BOOL CTE_BOOL IF ELSE FOR TO DOWNTO
%token PRINT READ AND OR NOT CTE_ENTERA CTE_REAL CTE_CADENA
%token POTENCIA_DOBLE MENOR_IGUAL MAYOR_IGUAL IGUAL DISTINTO

/* prioridades miniLang v4 */
%left OR
%left AND
%nonassoc '<' '>' MENOR_IGUAL MAYOR_IGUAL IGUAL DISTINTO
%left '+' '-'
%left '*' '/' '%'
%right POTENCIA_DOBLE
%right NOT CAMBIO_SIGNO

%%

raiz_programa_ml:
    /* El orden de estas listas impide declarar constantes después de variables. */
    PROGRAM ID '{' declaraciones_constantes declaraciones_variables instrucciones '}' { free($2); }
    ;

declaraciones_constantes:
    %empty
    | declaraciones_constantes declaracion_constante
    ;

declaracion_constante:
    CONST ID '=' valor_constante ';'
        { declarar($2, $4, true, $4, @2.first_line); }
    /* El punto y coma permite reanudar el análisis tras una declaración errónea. */
    | CONST error ';' { yyerrok; }
    ;

valor_constante:
    CTE_ENTERA     { $$ = ENTERO; }
    | CTE_REAL     { $$ = DECIMAL; }
    | CTE_BOOL     { $$ = LOGICO; }
    | '-' CTE_ENTERA { $$ = ENTERO; }
    | '-' CTE_REAL   { $$ = DECIMAL; }
    ;

declaraciones_variables:
    %empty
    | declaraciones_variables declaracion_variable
    ;

declaracion_variable:
    VAR ID ':' tipo ';'
        { declarar($2, $4, false, INVALIDO, @2.first_line); }
    | VAR ID ':' tipo '=' valor_asignado ';'
        { declarar($2, $4, false, $6, @2.first_line); }
    | VAR error ';' { yyerrok; }
    ;

/* Se conserva el tipo para comprobar condiciones, pero no se propaga un valor ausente. */
inicio_valor:
    %empty { $$ = usos_sin_inicializar; }
    ;

valor_asignado:
    inicio_valor expresion { $$ = $1 == usos_sin_inicializar ? $2 : INVALIDO; }
    ;

tipo:
    INT    { $$ = ENTERO; }
    | REAL { $$ = DECIMAL; }
    | BOOL { $$ = LOGICO; }
    ;

instrucciones:
    %empty
    | instrucciones instruccion
    ;

instruccion:
    ID '=' valor_asignado ';' { asignar($1, @1.first_line, $3, false); }
    | PRINT '(' expresion ')' ';'
    | PRINT '(' CTE_CADENA ')' ';'
    | READ '(' ID ')' ';' { asignar($3, @3.first_line, INVALIDO, true); }
    | condicion bloque { restaurar($1, false); }
    | alternativa bloque { restaurar($1, true); }
    | recorrido bloque { restaurar($1, false); }
    | error ';' { yyerrok; }
    ;

condicion:
    IF '(' expresion ')'
    {
        exigir($3, LOGICO, @3.first_line, "la condición del if debe ser de tipo bool");
        $$ = guardar();
    }
    ;

alternativa:
    condicion bloque ELSE
    {
        $$ = guardar();
        restaurar($1, false);
    }
    ;

recorrido:
    FOR '(' ID '=' valor_asignado direccion expresion ')'
    {
        exigir($5, ENTERO, @5.first_line, "el límite inicial debe ser int");
        exigir($7, ENTERO, @7.first_line, "el límite final debe ser int");
        controlar($3, @3.first_line, $5);
        $$ = guardar();
    }
    ;

bloque:
    '{' instrucciones '}'
    ;

direccion:
    TO
    | DOWNTO
    ;

expresion:
    ID { $$ = usar($1, @1.first_line); }
    | CTE_ENTERA { $$ = ENTERO; }
    | CTE_REAL { $$ = DECIMAL; }
    | CTE_BOOL { $$ = LOGICO; }
    | '(' expresion ')' { $$ = $2; }
    | NOT expresion %prec NOT { $$ = unario("not", $2, @1.first_line); }
    | '-' expresion %prec CAMBIO_SIGNO { $$ = unario("-", $2, @1.first_line); }
    | expresion POTENCIA_DOBLE expresion
        { $$ = combinar($1, $3, ENTEROS, "**", @2.first_line); }
    | expresion '*' expresion
        { $$ = combinar($1, $3, ARITMETICA, "*", @2.first_line); }
    | expresion '/' expresion
        { $$ = combinar($1, $3, DIVISION, "/", @2.first_line); }
    | expresion '%' expresion
        { $$ = combinar($1, $3, ENTEROS, "%", @2.first_line); }
    | expresion '+' expresion
        { $$ = combinar($1, $3, ARITMETICA, "+", @2.first_line); }
    | expresion '-' expresion
        { $$ = combinar($1, $3, ARITMETICA, "-", @2.first_line); }
    | expresion '<' expresion
        { $$ = combinar($1, $3, ORDEN, "<", @2.first_line); }
    | expresion '>' expresion
        { $$ = combinar($1, $3, ORDEN, ">", @2.first_line); }
    | expresion MENOR_IGUAL expresion
        { $$ = combinar($1, $3, ORDEN, "<=", @2.first_line); }
    | expresion MAYOR_IGUAL expresion
        { $$ = combinar($1, $3, ORDEN, ">=", @2.first_line); }
    | expresion IGUAL expresion
        { $$ = combinar($1, $3, IGUALDAD, "==", @2.first_line); }
    | expresion DISTINTO expresion
        { $$ = combinar($1, $3, IGUALDAD, "!=", @2.first_line); }
    | expresion AND expresion
        { $$ = combinar($1, $3, LOGICA, "and", @2.first_line); }
    | expresion OR expresion
        { $$ = combinar($1, $3, LOGICA, "or", @2.first_line); }
    ;

%%

void yyerror(const char *mensaje)
{
    fprintf(stderr, "LÍNEA %d. ERROR SINTÁCTICO: %s [MY-4K]\n",
            yylloc.first_line, mensaje);
    errores_sintacticos++;
}



int main(int cantidad_argumentos, char *argumentos[])
{
    int resultado;

    if (cantidad_argumentos != 2)
    {
        fprintf(stderr, "Uso: %s fichero.min\n", argumentos[0]);
        return EXIT_FAILURE;
    }

    yyin = fopen(argumentos[1], "r");
    if (yyin == NULL)
    {
        fprintf(stderr, "No se puede abrir el fichero de entrada: %s\n", argumentos[1]);
        return EXIT_FAILURE;
    }

    resultado = yyparse();
    fclose(yyin);
    while (tabla)
    {
        struct registro_ambito_ml *siguiente = tabla->siguiente;
        free(tabla->nombre);
        free(tabla);
        tabla = siguiente;
    }

    if (resultado != 0 || errores_sintacticos != 0 || errores_lexicos != 0 || errores_semanticos != 0)
    {
        fprintf(stderr, "Análisis finalizado con %d errores sintácticos, %d errores léxicos y %d errores semánticos.\n",
                errores_sintacticos, errores_lexicos, errores_semanticos);
        return EXIT_FAILURE;
    }

    printf("Análisis completado correctamente.\nNo se detectaron errores.\nVerificación: OK-ML\n");
    printf("Número de líneas: %d\n",
           hay_entrada_ml ? acumula_saltos_ml - ultimo_fue_salto_ml : 0);
    return EXIT_SUCCESS;
}
