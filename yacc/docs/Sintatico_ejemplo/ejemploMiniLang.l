%{
  #include "y.tab.h"
  int nLineas=0;
%}
entero	[0-9]+
real	{entero}+[.]{entero}
iden	[a-zA-Z][a-zA-Z0-9]*
%%
{entero}|{real}	{printf("\n [LEX] NUM");
	 	 return NUM;
		}
[ \t]	;
const  { printf("\n [LEX] CONST");
    return CONST;}
program  { printf("\n [LEX] PROGRAM");
    return PROGRAM;}

{iden}	{ printf("\n [LEX] ID");
	 return ID;
	}
\n  { nLineas++;
    }

.	{printf("\n LEX [%c]",yytext[0]);
     return yytext[0];}

%%

int yywrap(){
    return 1;
}
