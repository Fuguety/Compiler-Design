/* miniLang-lex rev. 2.3 */
%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "minilang.tab.h"

int acumula_saltos_ml = 1;
int errores_lexicos = 0;
int hay_entrada_ml = 0;
int ultimo_fue_salto_ml = 0;
static int linea_inicio_comentario = 0;

/* Conserva el número de líneas incluso si el archivo termina con un salto. */
#define YY_USER_ACTION yylloc.first_line = yylloc.last_line = acumula_saltos_ml; hay_entrada_ml = 1; ultimo_fue_salto_ml = 0;

static void error_lexico(const char *descripcion);
%}

%option noyywrap noinput nounput
%x COMENTARIO

digito          [0-9]
letra           [A-Za-z]
identificador   ({letra}|_)({letra}|{digito}|_)*
entero          {digito}+
exponente       [eE][+-]?{digito}+
real_decimal    {digito}+\.{digito}+
real            ({real_decimal}({exponente})?|{entero}{exponente})
cadena          \"[^\"\r\n]*\"

%%

"program"       { return PROGRAM; }
"var"           { return VAR; }
"const"         { return CONST; }
"int"           { return INT; }
"real"          { return REAL; }
"bool"          { return BOOL; }
"true"|"false"  { return CTE_BOOL; }
"if"            { return IF; }
"else"          { return ELSE; }
"for"           { return FOR; }
"to"            { return TO; }
"downto"        { return DOWNTO; }
"print"         { return PRINT; }
"read"          { return READ; }
"and"           { return AND; }
"or"            { return OR; }
"not"           { return NOT; }

"//"[^\r\n]*   { /* Comentario de una línea. */ }
"/*"            { linea_inicio_comentario = acumula_saltos_ml; BEGIN(COMENTARIO); }
<COMENTARIO>"*/" { BEGIN(INITIAL); }
<COMENTARIO>\r\n { acumula_saltos_ml++; }
<COMENTARIO>\n   { acumula_saltos_ml++; }
<COMENTARIO>\r   { acumula_saltos_ml++; }
<COMENTARIO>.    { /* Contenido del comentario. */ }
<COMENTARIO><<EOF>> {
                    fprintf(stderr,
                            "LINEA %d. ERROR LEXICO: comentario de varias lineas sin cerrar [ML-7Q]\n",
                            linea_inicio_comentario);
                    errores_lexicos++;
                    BEGIN(INITIAL);
                  }

"**"            { return POTENCIA_DOBLE; }
"<="            { return MENOR_IGUAL; }
">="            { return MAYOR_IGUAL; }
"=="            { return IGUAL; }
"!="            { return DISTINTO; }
"="|"+"|"-"|"*"|"/"|"%"|"<"|">" { return yytext[0]; }
";"|":"|"("|")"|"{"|"}" { return yytext[0]; }

{cadena}         { return CTE_CADENA; }
\"[^\"\r\n]*  { error_lexico("cadena sin cerrar"); }

{real}           { return CTE_REAL; }
{digito}+(\.{digito}+)?[eE][+-]? { error_lexico("constante numerica mal formada"); }
{digito}+(\.{digito}+)?({exponente})?({letra}|_)({letra}|{digito}|_)* { error_lexico("constante numerica mal formada"); }
{digito}+\.{digito}*\.[0-9.]*([eE][+-]?{digito}*)? { error_lexico("constante numerica mal formada"); }
\.{digito}+({exponente})? { error_lexico("constante numerica mal formada"); }
{entero}         { return CTE_ENTERA; }
{identificador}  {
                    yylval.nombre = strdup(yytext);
                    if (!yylval.nombre)
                    {
                        YY_FATAL_ERROR("Sin memoria para el identificador");
                    }
                    return ID;
                  }

[ \t]+           { /* Espacios. */ }
\r\n             { hay_entrada_ml = 1; acumula_saltos_ml++; ultimo_fue_salto_ml = 1; }
\n               { hay_entrada_ml = 1; acumula_saltos_ml++; ultimo_fue_salto_ml = 1; }
\r               { hay_entrada_ml = 1; acumula_saltos_ml++; ultimo_fue_salto_ml = 1; }
.                { error_lexico("caracter no reconocido"); }

<<EOF>>          { yylloc.first_line = acumula_saltos_ml; return 0; }

%%



static void error_lexico(const char *descripcion)
{
    fprintf(stderr, "LINEA %d. ERROR LEXICO: %s: %s [ML-7Q]\n",
            acumula_saltos_ml, descripcion, yytext);
    errores_lexicos++;
}
