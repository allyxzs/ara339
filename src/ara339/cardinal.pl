:- encoding(utf8).
% cardinal.pl — cardinais: comparações, Cantor e o contínuo.
% ARA 339 — Teoria dos Conjuntos, por allyxzs.

:- module(cardinal, [
    cardinal_potencia/2,
    cantor_maior/2,
    diagonal_binaria/2,
    enumeravel_q/1
]).

:- use_module(conjuntos).

% cardinal_potencia(+A, -N): |P(A)| = 2^|A|.
cardinal_potencia(A, N) :-
    potencia(A, P),
    length(P, N).

% cantor_maior(+A, -Texto): |P(A)| > |A| (teorema de Cantor).
cantor_maior(A, Texto) :-
    cardinalidade(A, N),
    cardinal_potencia(A, M),
    format(atom(Texto),
           '|P(A)| = ~w > |A| = ~w: nenhum conjunto é bijetivo com seu conjunto das partes',
           [M, N]).

% diagonal_binaria(+Seqs, -D): dada uma lista de sequências binárias
% (listas de 0/1), D é a sequência diagonal: o bit i de D é o
% contrário do bit i da i-ésima sequência. D difere de todas as
% sequências listadas — é o argumento diagonal de Cantor para |R| > |N|.
diagonal_binaria(Seqs, D) :-
    findall(B,
            ( nth0(I, Seqs, S),
              nth0(I, S, Bit),
              B is 1 - Bit ),
            D).

% enumeravel_q(+N): afirmação didática de que Q é enumerável
% (a enumeração concreta está em racionais/2, em conjuntos.pl).
enumeravel_q(N) :-
    racionais(N, _).
