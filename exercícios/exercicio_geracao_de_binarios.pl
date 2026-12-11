% Gera todos os numeros binarios de 3 digitos.

% digitos binarios (FATOS):
digito(0).
digito(1).

% restricoes para a solucao (INFERENCIAS):
binario(N) :-
    N = (A, B, C),
    digito(A),
    digito(B),
    digito(C).

% TESTE:
% ?- binario(N).
