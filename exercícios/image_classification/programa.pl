/*
%% INE5416 - Paradigmas de Programação
%% Bruno Aurélio Rôzza de Moura Campos (14104255)
%% William Muller (14101401)

   RECOMENDACOES:
   - O nome deste arquivo deve ser 'programa.pl'
   - O nome do banco de dados deve ser 'desenhos.pl'
   - Dicas de uso podem ser obtidas na execucação:
     ?- menu.

   - Exemplo de uso:
     ?- load.
     ?- searchAll(id1).
*/
%%T2A

% xy(Id, X, Y)       : ponto inicial (primeiro) e deslocamentos de cada desenho
% historico(Id, X, Y): historico de insercoes, a mais recente primeiro (usado por undo)
% xylast(X, Y)       : posicao atual da tartaruga
% ang(G)             : direcao atual da tartaruga, em graus
% idlast(N)          : numero do ultimo identificador de desenho criado
:- dynamic xy/3, historico/3, xylast/2, ang/1, idlast/1.

% Apaga o estado da memoria e carrega os desenhos a partir de um arquivo de banco de dados
load :-
    retractall(xy(_,_,_)),
    retractall(historico(_,_,_)),
    retractall(xylast(_,_)),
    retractall(ang(_)),
    retractall(idlast(_)),
    setup_call_cleanup(
        open('desenhos.pl', read, Stream),
        load_terms(Stream),
        close(Stream)).

load_terms(Stream) :-
    read(Stream, Data),
    (   Data == end_of_file
    ->  true
    ;   Data = (:- Diretiva)
    ->  call(Diretiva),
        load_terms(Stream)
    ;   assertz(Data),
        load_terms(Stream)
    ).

% Ponto de deslocamento, se <Id> existente
new(Id,X,Y) :-
    xy(Id,_,_),
    !,
    assertz(xy(Id,X,Y)),
    asserta(historico(Id,X,Y)).

% Ponto inicial, caso contrario
new(Id,X,Y) :-
    asserta(xy(Id,X,Y)),
    asserta(historico(Id,X,Y)).

% Exibe opcoes de busca
search :-
    write('searchAll(Id).     -> Ponto inicial e todos os deslocamentos de <Id>'), nl,
    write('searchFirst(Id,N). -> Ponto inicial e os <N-1> primeiros deslocamentos de <Id>'), nl,
    write('searchLast(Id,N).  -> Lista os <N> ultimos deslocamentos de <Id>'), nl.

searchAll(Id) :-
    listing(xy(Id,_,_)).

% Exibe opcoes de alteracao
change :-
    write('change(Id,X,Y,Xnew,Ynew).  -> Altera um ponto de <Id>'), nl,
    write('changeFirst(Id,Xnew,Ynew). -> Altera o ponto inicial de <Id>'), nl,
    write('changeLast(Id,Xnew,Ynew).  -> Altera o deslocamento final de <Id>'), nl.

% Exibe opcoes de remocao
remove :-
    write('remove(Id,X,Y). -> Remove o ponto (X,Y) de <Id>'), nl.

% Grava os desenhos da memoria em arquivo
commit :-
    setup_call_cleanup(
        open('desenhos.pl', write, Stream),
        with_output(Stream,
                    forall(member(P, [xy/3, historico/3, xylast/2, ang/1, idlast/1]),
                           listing(user:P))),
        close(Stream)).

with_output(Stream, Goal) :-
    current_output(Old),
    setup_call_cleanup(set_output(Stream), Goal, set_output(Old)).

% Exibe menu principal
menu :-
    write('load.        -> Carrega todos os desenhos do banco de dados para a memoria'), nl,
    write('new(Id,X,Y). -> Insere um deslocamento no desenho com identificador <Id>'), nl,
    write('                (se primeira insercao, trata-se de um ponto inicial)'), nl,
    write('search.      -> Consulta pontos dos desenhos'), nl,
    write('change.      -> Modifica um deslocamento existente do desenho'), nl,
    write('remove.      -> Remove um determinado deslocamento existente do desenho'), nl,
    write('undo.        -> Remove o deslocamento inserido mais recentemente'), nl,
    write('commit.      -> Grava alteracoes de todos dos desenhos no banco de dados'), nl.

%%questao 2: implemente as funcionalidades do menu

% points(Id, Pontos): pontos de <Id> na ordem em que foram inseridos
points(Id, Pontos) :-
    findall([Id, X, Y], xy(Id, X, Y), Pontos).

% last_ref(Fato, Ref): referencia da ultima clausula que unifica com <Fato>
last_ref(Fato, Ref) :-
    findall(Fato-R, clause(Fato, true, R), Todos),
    last(Todos, Fato-Ref).

%– searchFirst(Id,N). → Lista ponto inicial e N − 1 deslocamentos iniciais de Id
searchFirst(Id, N) :-
    points(Id, Todos),
    forall(( nth1(I, Todos, Ponto), I =< N ),
           ( write(Ponto), write(' ') )),
    nl.

%– searchLast(Id,N). → Lista os N ultimos deslocamentos de Id
searchLast(Id, N) :-
    points(Id, Todos),
    length(Todos, S),
    Inicio is max(0, S - N),
    forall(( nth0(I, Todos, Ponto), I >= Inicio ),
           ( write(Ponto), write(' ') )),
    nl.

%– remove(Id,X,Y). → Remove o ponto (X,Y) de Id
remove(Id, X, Y) :-
    retract(xy(Id, X, Y)),
    !,
    ignore(retract(historico(Id, X, Y))).

%– undo. → Remove o deslocamento inserido mais recentemente
undo :-
    retract(historico(Id, X, Y)),
    !,
    last_ref(xy(Id, X, Y), Ref),
    erase(Ref).

%– change(Id,X,Y,Xnew,Ynew). → Altera um ponto de Id
change(Id, X, Y, Xnew, Ynew) :-
    xy(Id, X, Y),
    !,
    rebuild(xy(Id, X, Y), xy(Id, Xnew, Ynew)),
    rebuild(historico(Id, X, Y), historico(Id, Xnew, Ynew)).

% rebuild(Antigo, Novo): troca cada clausula igual a <Antigo> por <Novo>, mantendo a ordem
rebuild(Antigo, Novo) :-
    functor(Antigo, Nome, Aridade),
    functor(Qualquer, Nome, Aridade),
    findall(Qualquer, Qualquer, Todos),
    retractall(Qualquer),
    forall(member(C, Todos),
           (   C == Antigo
           ->  assertz(Novo)
           ;   assertz(C)
           )).

%– changeFirst(Id,Xnew,Ynew). → Altera o ponto inicial de Id
changeFirst(Id, Xnew, Ynew) :-
    remove(Id, _, _),
    asserta(xy(Id, Xnew, Ynew)),
    asserta(historico(Id, Xnew, Ynew)).

%– changeLast(Id,Xnew,Ynew). → Altera o deslocamento final de Id
changeLast(Id, Xnew, Ynew) :-
    last_ref(xy(Id, X, Y), Ref),
    erase(Ref),
    ignore(retract(historico(Id, X, Y))),
    assertz(xy(Id, Xnew, Ynew)),
    asserta(historico(Id, Xnew, Ynew)).

%%questao 3
quadrado(Id, X, Y, Lado) :-
    new(Id, X, Y),
    new(Id, Lado, 0),
    new(Id, 0, Lado),
    NLado is (-1) * Lado,
    new(Id, NLado, 0).

%%questao 4
figura(Id, X, Y) :-
    Right is X*2,
    BigLeft is (-2)*X,
    Left is (-1)*X,
    Up is (-1)*Y,
    new(Id, X, Y),
    new(Id, Right, 0),
    new(Id, 0, Y),
    new(Id, X, 0),
    new(Id, 0, Y),
    new(Id, BigLeft, 0),
    new(Id, 0, Up),
    new(Id, Left, 0),
    new(Id, 0, Up).

%%questao 5
% Cria <N> copias de <Id> (Id_r1 ... Id_rN), cada uma deslocada de (Dx*T, Dy*T)
replica(Id, N, Dx, Dy) :-
    findall(X-Y, xy(Id, X, Y), [X0-Y0|Deslocamentos]),
    forall(between(1, N, T),
           (   atomic_list_concat([Id, '_r', T], NewId),
               NewX is X0 + Dx*T,
               NewY is Y0 + Dy*T,
               new(NewId, NewX, NewY),
               forall(member(X-Y, Deslocamentos), new(NewId, X, Y))
           )).


%%T2B
/*
   Programacao Logica - Prof. Alexandre G. Silva - UFSC
     Versao inicial     : 30set2015
     Adicao de gramatica: 15out2015
     Ultima atualizacao : 12out2016

   RECOMENDACOES:

   - O nome deste arquivo deve ser 'programa.pl'
   - O nome do banco de dados deve ser 'desenhos.pl'
   - O nome do arquivo de gramatica deve ser 'gramatica.pl'

   - Dicas de uso podem ser obtidas na execucação:
     ?- menu.

   - Exemplo de uso:
     ?- load.
     ?- searchAll(id1).

   - Exemplos de uso da gramatica:
     ?- comando([pf, '10'], []).
     Ou simplesmente:
     ?- cmd("pf 10").

     ?- comando([repita, '5', '[', pf, '50', gd, '45', ']'], []).
     Ou simplesmente:
     ?- cmd("repita 5[pf 50 gd 45]").

   - Colocar o nome e matricula de cada integrante do grupo
     nestes comentarios iniciais do programa
*/

:- set_prolog_flag(double_quotes, codes).
:- initialization(new0).

% Carrega a gramatica e o banco de dados, e prepara a tartaruga
% (por padrao no centro da tela de 1000x1000, apontando para 90 graus)
new0 :-
    consult('gramatica.pl'),
    load,
    ( ang(_)      -> true ; new_angle(90) ),
    ( xylast(_,_) -> true ; asserta(xylast(500, 500)) ),
    ( idlast(N)   -> true ; N = 1, asserta(idlast(N)) ),
    atom_concat(id, N, Id),
    nb_setval(lapis, 1),
    nb_setval(indexId, N),
    nb_setval(atualId, Id),
    (   xy(Id, _, _)
    ->  true
    ;   xylast(X, Y),
        new(Id, X, Y)
    ).

new_angle(Ang) :-
    retractall(ang(_)),
    asserta(ang(Ang)).

% Move a tartaruga; so desenha (grava o deslocamento) se o lapis estiver abaixado
deslocar(X, Y) :-
    nb_getval(lapis, L),
    nb_getval(atualId, Id),
    xylast(OldX, OldY),
    (   L =:= 1
    ->  new(Id, X, Y)
    ;   true
    ),
    retractall(xylast(_, _)),
    NewX is OldX + X,
    NewY is OldY + Y,
    asserta(xylast(NewX, NewY)).


%%– Acrescente uma nova funcionalidade à gramática e implemente seu respectivo predicado.
%%– parafrente
parafrente(N) :-
    ang(G),
    X is cos((G*pi)/180)*N,
    Y is sin((G*pi)/180)*N,
    deslocar(X, Y).

%%– paratras
paratras(N) :-
    M is -N,
    parafrente(M).

%%– giradireita
giradireita(G) :-
    ang(H),
    Angle is H + G,
    new_angle(Angle).

%%– giraesquerda
giraesquerda(G) :-
    ang(H),
    Angle is H - G,
    new_angle(Angle).

%%– repita: implementado diretamente na gramatica (gramatica.pl)

%%– usenada
usenada :-
    nb_setval(lapis, 0).

%%– uselapis: abaixa o lapis e comeca um novo desenho na posicao atual
uselapis :-
    nb_setval(lapis, 1),
    nb_getval(indexId, LastID),
    NumID is LastID + 1,
    nb_setval(indexId, NumID),
    retractall(idlast(_)),
    asserta(idlast(NumID)),
    atom_concat(id, NumID, Id),
    nb_setval(atualId, Id),
    (   NumID >= 1
    ->  xylast(X, Y),
        new(Id, X, Y)
    ;   true
    ).

%%– tartaruga
tartaruga :-
    retractall(xy(_, _, _)),
    retractall(historico(_, _, _)),
    nb_setval(indexId, -1),
    uselapis,
    nb_getval(atualId, Id),
    new(Id, 500, 500),
    retractall(xylast(_, _)),
    asserta(xylast(500, 500)),
    new_angle(90).
