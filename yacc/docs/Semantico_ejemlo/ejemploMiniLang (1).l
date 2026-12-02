%{
  #include "y.tab.h"
  int nLineas=0;
%}
entero	[0-9]+
real	{entero}+[.]{entero}
iden	[a-zA-Z][a-zA-Z0-9]*
%%
{entero} {
            printf("\n NUM");
            yylval.tipo = 1; //es una cte entera
            return NUM;
        }
{real}	{
            printf("\n NUM");
            yylval.tipo = 2; //es una cte real
            return NUM;
		}
[ \t]	;
const  { printf("\n CONST");
    return CONST;}
program  { printf("\n PROGRAM");
    return PROGRAM;}

{iden}	{
            printf("\n ID");
            strcpy(yylval.nombreId,yytext);
            return ID;
        }
\n  { nLineas++;
    }

.	{printf("\n [%c]",yytext[0]);
     return yytext[0];}

%%

int yywrap(){
    return 1;
}
