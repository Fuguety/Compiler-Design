%{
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
%}

%define parse.error verbose
%start raiz_programa_ml

%token PROGRAM VAR CONST INT REAL BOOL CTE_BOOL IF ELSE FOR TO DOWNTO
%token PRINT READ AND OR NOT ID CTE_ENTERA CTE_REAL CTE_CADENA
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
    PROGRAM ID '{' declaraciones_constantes declaraciones_variables instrucciones '}'
    ;

declaraciones_constantes:
    %empty
    | declaraciones_constantes declaracion_constante
    ;

declaracion_constante:
    CONST ID '=' valor_constante ';'
    /* El punto y coma permite reanudar el análisis tras una declaración errónea. */
    | CONST error ';' { yyerrok; }
    ;

valor_constante:
    CTE_ENTERA
    | CTE_REAL
    | CTE_BOOL
    | '-' CTE_ENTERA
    | '-' CTE_REAL
    ;

declaraciones_variables:
    %empty
    | declaraciones_variables declaracion_variable
    ;

declaracion_variable:
    VAR ID ':' tipo ';'
    | VAR ID ':' tipo '=' expresion ';'
    | VAR error ';' { yyerrok; }
    ;

tipo:
    INT
    | REAL
    | BOOL
    ;

instrucciones:
    %empty
    | instrucciones instruccion
    ;

instruccion:
    ID '=' expresion ';'
    | PRINT '(' expresion ')' ';'
    | PRINT '(' CTE_CADENA ')' ';'
    | READ '(' ID ')' ';'
    | IF '(' expresion ')' bloque
    | IF '(' expresion ')' bloque ELSE bloque
    | FOR '(' ID '=' expresion direccion expresion ')' bloque
    /* Se descarta la instrucción incompleta y se continúa con la siguiente. */
    | error ';' { yyerrok; }
    ;

bloque:
    '{' instrucciones '}'
    ;

direccion:
    TO
    | DOWNTO
    ;

expresion:
    ID
    | CTE_ENTERA
    | CTE_REAL
    | CTE_BOOL
    | '(' expresion ')'
    | NOT expresion %prec NOT
    | '-' expresion %prec CAMBIO_SIGNO
    | expresion POTENCIA_DOBLE expresion
    | expresion '*' expresion
    | expresion '/' expresion
    | expresion '%' expresion
    | expresion '+' expresion
    | expresion '-' expresion
    | expresion '<' expresion
    | expresion '>' expresion
    | expresion MENOR_IGUAL expresion
    | expresion MAYOR_IGUAL expresion
    | expresion IGUAL expresion
    | expresion DISTINTO expresion
    | expresion AND expresion
    | expresion OR expresion
    ;

%%

void yyerror(const char *mensaje)
{
    fprintf(stderr, "LÍNEA %d. ERROR SINTÁCTICO: %s [MY-4K]\n",
            acumula_saltos_ml, mensaje);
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

    if (resultado != 0 || errores_sintacticos != 0 || errores_lexicos != 0)
    {
        fprintf(stderr, "Análisis finalizado con %d errores sintácticos y %d errores léxicos.\n",
                errores_sintacticos, errores_lexicos);
        return EXIT_FAILURE;
    }

    printf("Análisis sintáctico completado correctamente.\n");
    printf("Número de líneas: %d\n",
           hay_entrada_ml ? acumula_saltos_ml - ultimo_fue_salto_ml : acumula_saltos_ml);
    return EXIT_SUCCESS;
}
