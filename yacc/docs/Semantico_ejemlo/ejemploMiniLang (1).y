%{

#include <string.h>
#include <math.h>
#include <stdlib.h>
#include <stdio.h>
extern int nLineas;
void yyerror(const char* msg) {
    fprintf(stderr, "ERROR Línea %d: %s\n", nLineas,msg);
}
int yylex(void);
FILE *yyin;

//elementos de la tabla de símbolos
struct simbolo{
    char nombre[30];
    int tipo; //codificado 1 entero 2 real
    int cte; //1 sí es constante 0 no es
    int inicializado; //1 sí inicializado 0 no
};
struct simbolo tablaSimbolos[50];
int dim = 0;

int buscarSimbolo(struct simbolo tablaSimbolos[],char nombre[30],int dim);
%}
%union{
    char nombreId[30];
    int tipo;
}
%token 	<nombreId>ID
%token  PROGRAM
%token  CONST
%token 	<tipo>NUM

%%
programa:	PROGRAM ID '{' cuerpo '}' {printf("\n Sintaxis correcta. Numero de lineas %d\n",nLineas);}
   ;
cuerpo: declaracionCtes //aquí habrá más cosas
;
declaracionCtes: /*vacia*/ 
                  | declaracionCte declaracionCtes
                  ;
 
 declaracionCte: CONST ID '=' NUM ';'{
     printf("\nDeclaracion cte");
     int pos = buscarSimbolo(tablaSimbolos,$2,dim);
     if (pos != -1){
         yyerror("Identificador redeclarado");
     }
     else{
         //lo añado
         printf("\n Añado %s",$2);
         tablaSimbolos[dim].tipo = $4;
         tablaSimbolos[dim].cte  = 1;
         tablaSimbolos[dim].inicializado  = 1;
         strcpy(tablaSimbolos[dim].nombre,$2);
         dim++;
     }
 }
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
    
int buscarSimbolo(struct simbolo tablaSimbolos[],char nombre[50],int dim){
        for (int i=0;i<dim;i++){
            if (strcmp(nombre,tablaSimbolos[i].nombre) == 0){
                return i;
            }
        }
        return -1;
}


