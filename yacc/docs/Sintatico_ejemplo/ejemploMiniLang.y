%{

#include <string.h>
#include <math.h>
#include <stdlib.h>
#include <stdio.h>

void yyerror(const char* msg) {
    fprintf(stderr, "%s\n", msg);
}
int yylex(void);
FILE *yyin;

extern int nLineas;
%}

%token 	ID
%token  PROGRAM
%token  CONST
%token 	NUM

%%
programa:	PROGRAM ID '{' cuerpo '}' {printf("\n [YACC] Sintaxis correcta. Numero de lineas %d\n",nLineas);}
   ;
cuerpo: declaracionCtes //aquí habrá más cosas
;
declaracionCtes: /*vacia*/ {printf("\n [YACC] Regla epsilon");}
                  | declaracionCte declaracionCtes
                  ;
 
declaracionCte: CONST ID '=' NUM ';'{printf("\n[YACC] Declaracion cte");}
                ;


%%

int main()
{
    yyin=fopen("ejemplo.mini","r");
    if (yyin == NULL){
        printf("\n ERROR de apertura");
        return 0;
    }
    yyparse();
 
}


