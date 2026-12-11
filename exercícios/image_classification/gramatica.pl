/*
Bruno Aurelio Rozza de Moura Campos (14104255)
William Muller (14101401)

   Programacao Logica - Prof. Alexandre G. Silva - UFSC
     Versao inicio      : 15out2015
     Adicao de repeticao: 12out2016

   Gramatica para implementacao de um subconjunto de comandos da Linguagem LOGO

   Area de teste:
     - https://turtleacademy.com/playground/pt

   Documentacao:
     - pf numero (ex: pf 50)
         'para frente' - avanca o numero de passos indicados pelo numero.
     - pt numero (ex: pt 100)
         'para tras' - recua o numero de passos indicados pelo numero.
     - gd numero (ex: gd 90)
         'gira `a direita' - gira a direita tantos graus quanto indicados.
     - ge numero (ex: ge 45)
         'gira `a esquerda' - gira a esquerda tantos graus quanto indicados.
     - repita numero <comando> (ex: repita 8[pf 50 gd 45])
         Repete comando/programa tantas vezes quanto indicadas pelo numero.
     - un
         'use nada' - levanta o lapis, nao deixando mais traço ao se deslocar.
     - ul
         'use lapis' - usa o lapis, desenhando/escrevendo ao se deslocar.
     - tartaruga
         Limpa os desenhos e reinicia no centro da tela (origem).

   Observacao:
     - Nao tente executar um comando sem antes carregar 'programa.pl'
*/

programa --> [].
programa --> comando, programa.

comando --> [pf], [N],  { atom_number(N, X), parafrente(X) }.
comando --> [pt], [N],  { atom_number(N, X), paratras(X) }.
comando --> [gd], [G],  { atom_number(G, X), giradireita(X) }.
comando --> [ge], [G],  { atom_number(G, X), giraesquerda(X) }.
comando --> [repita], [N], bloco_inicio, bloco(Corpo), bloco_fim,
    { atom_number(N, X), forall(between(1, X, _), phrase(programa, Corpo)) }.
comando --> [un],  { usenada }.
comando --> [ul],  { uselapis }.
comando --> [tartaruga],  { tartaruga }.


%---------------------------------------------------


bloco_inicio --> ['['].
bloco_fim --> [']'].

% bloco(Tokens): tokens do corpo de um 'repita', incluindo blocos aninhados
bloco([T|Ts]) --> [T], { T \== '[', T \== ']' }, bloco(Ts).
bloco(Ts) --> ['['], bloco(Dentro), [']'], bloco(Resto),
    { append(['['|Dentro], [']'|Resto], Ts) }.
bloco([]) --> [].


%---------------------------------------------------


% cmd(Comando): executa um programa LOGO dado como string, atomo ou lista de codigos
cmd(Comando) :-
    tokens(Comando, Tokens),
    phrase(programa, Tokens).

% tokens(Texto, Tokens): separa o texto em atomos, isolando '[' e ']'
tokens(Texto, Tokens) :-
    text_to_string(Texto, S0),
    atomic_list_concat(P1, '[', S0), atomic_list_concat(P1, ' [ ', S1),
    atomic_list_concat(P2, ']', S1), atomic_list_concat(P2, ' ] ', S2),
    split_string(S2, " \t\r\n", " \t\r\n", Partes),
    exclude(==(""), Partes, Validas),
    maplist(atom_string, Tokens, Validas).


%---------------------------------------------------
% Referencias:
% http://www.pathwayslms.com/swipltuts/dcg/
% https://en.wikibooks.org/wiki/Prolog/Definite_Clause_Grammars
