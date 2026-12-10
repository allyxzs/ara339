:- encoding(utf8).
% demo.pl — demonstração determinística do ARA 339.
% ARA 339 — Teoria dos Conjuntos, por allyxzs.
% A saída é determinística: nenhum relógio, nenhum aleatório.

:- module(demo, [imprimir_demo/0]).

:- use_module(conjuntos).
:- use_module(funcoes).
:- use_module(cardinal).

imprimir_demo :-
    format('ARA 339 — Teoria dos Conjuntos~n'),
    format('Tudo começa com o vazio.~n'),
    format('== Fundamentos ==~n'),
    vazio(V),
    format('∅ = ~w~n', [V]),
    format('0 = ∅, 1 = {∅}, 2 = {∅, {∅}}~n'),
    uniao([a, b], [b, c], U),
    format('{a,b} ∪ {b,c} = ~w~n', [U]),
    intersecao([a, b], [b, c], I),
    format('{a,b} ∩ {b,c} = ~w~n', [I]),
    diferenca([a, b, c], [b], D),
    format('{a,b,c} \\ {b} = ~w~n', [D]),
    ( subconjunto([a, b], [a, b, c]) -> S1 = sim ; S1 = não ),
    format('{a,b} ⊆ {a,b,c}: ~w~n', [S1]),
    format('== Conjunto das partes ==~n'),
    potencia([a, b, c], P),
    length(P, NP),
    format('P({a,b,c}) tem ~w elementos~n', [NP]),
    potencia([], P0),
    format('P(∅) = ~w~n', [P0]),
    potencia([a, b], PAB),
    ( memberchk([a], PAB) -> S2 = sim ; S2 = não ),
    format('{a} ∈ P({a,b}): ~w~n', [S2]),
    format('== Relações e funções ==~n'),
    F = [(a, 1), (b, 2)],
    ( eh_funcao(F) -> S3 = sim ; S3 = não ),
    format('f = [(a,1),(b,2)] é função: ~w~n', [S3]),
    ( injetiva(F) -> S4 = sim ; S4 = não ),
    ( sobrejetiva(F, [1, 2]) -> S5 = sim ; S5 = não ),
    ( bijetiva(F, [a, b], [1, 2]) -> S6 = sim ; S6 = não ),
    format('f é injetiva: ~w; sobrejetiva em [1,2]: ~w; bijetiva: ~w~n', [S4, S5, S6]),
    format('== Ordinais de von Neumann ==~n'),
    von_neumann(0, O0),
    von_neumann(1, O1),
    von_neumann(2, O2),
    von_neumann(3, O3),
    format('0 = ~w, 1 = ~w, 2 = ~w, 3 = ~w~n', [O0, O1, O2, O3]),
    format('== Cantor ==~n'),
    cardinal_potencia([a, b, c], NC),
    format('|P({a,b,c})| = ~w > |{a,b,c}| = 3~n', [NC]),
    FEnum = [[1], [0, 1], [0]],
    diagonal_cantor(FEnum, Diag),
    format('Diagonal de f = [[1],[0,1],[0]]: D = ~w~n', [Diag]),
    racionais(8, Qs),
    maplist(frac_texto_demo, Qs, QTxts),
    atomic_list_concat(QTxts, ', ', QTxt),
    format('Q é enumerável: ~w~n', [QTxt]),
    diagonal_binaria([[0, 1], [1, 0]], DB),
    format('|R| > |N|: a diagonal binária de [[0,1],[1,0]] é ~w~n', [DB]),
    format('== Alephs ==~n'),
    aleph_descricao(0, A0),
    format('~w~n', [A0]),
    aleph_descricao(1, A1),
    format('~w~n', [A1]),
    aleph_descricao(2, A2),
    format('~w~n', [A2]).

% frac_texto_demo(+Frac, -Texto): versão local para o demo.
frac_texto_demo(frac(P, 1), Texto) :- !,
    format(atom(Texto), '~w', [P]).
frac_texto_demo(frac(P, Q), Texto) :-
    format(atom(Texto), '~w/~w', [P, Q]).
