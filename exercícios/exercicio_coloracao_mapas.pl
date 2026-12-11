% Colore um mapa usando no maximo quatro cores,
% de modo que regioes adjacentes tenham cores distintas.

% cores disponiveis (FATOS):
cor(azul).
cor(verde).
cor(amarelo).
cor(vermelho).

% restricoes para a solucao (INFERENCIAS):
coloracao(A, B, C, D, E) :-
    cor(A), cor(B), cor(C), cor(D), cor(E),
    A \= B, A \= C, A \= D,
    B \= C, B \= E,
    C \= D, C \= E,
    D \= E.

% TESTE:
% ?- coloracao(A, B, C, D, E).
