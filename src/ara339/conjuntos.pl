:- encoding(utf8).
% conjuntos.pl — fundamentos da teoria dos conjuntos (ZFC, didático).
% ARA 339 — Teoria dos Conjuntos, por allyxzs.
% Um conjunto é representado por uma lista ORDENADA sem repetições
% (forma canônica via sort/2). Tudo é implementado do zero: união,
% interseção e diferença são fusões de listas ordenadas, e o conjunto
% das partes é construído por recursão. Nenhuma biblioteca de conjuntos.

:- module(conjuntos, [
    conjunto/2,
    vazio/1,
    pertence/2,
    uniao/3,
    intersecao/3,
    diferenca/3,
    subconjunto/2,
    conjunto_igual/2,
    produto_cartesiano/3,
    potencia/2,
    separacao/3,
    cardinalidade/2,
    von_neumann/2,
    diagonal_cantor/2,
    racionais/2,
    aleph_descricao/2
]).

% ---------- Forma canônica ----------

% conjunto(+Lista, -Conjunto): ordena e remove repetições.
conjunto(Lista, Conjunto) :-
    sort(Lista, Conjunto).

% vazio(-Conjunto): o conjunto vazio, ∅.
vazio([]).

% pertence(+X, +Conjunto): X ∈ Conjunto.
pertence(X, Conjunto) :-
    memberchk(X, Conjunto).

% ---------- Operações (fusão de listas ordenadas) ----------

% uniao(+A, +B, -U): A ∪ B.
uniao([], B, B) :- !.
uniao(A, [], A) :- !.
uniao([X|Xs], [Y|Ys], [X|U]) :-
    X @< Y, !,
    uniao(Xs, [Y|Ys], U).
uniao([X|Xs], [Y|Ys], [Y|U]) :-
    Y @< X, !,
    uniao([X|Xs], Ys, U).
uniao([X|Xs], [X|Ys], [X|U]) :-
    uniao(Xs, Ys, U).

% intersecao(+A, +B, -I): A ∩ B.
intersecao([], _, []) :- !.
intersecao(_, [], []) :- !.
intersecao([X|Xs], [Y|Ys], I) :-
    X @< Y, !,
    intersecao(Xs, [Y|Ys], I).
intersecao([X|Xs], [Y|Ys], I) :-
    Y @< X, !,
    intersecao([X|Xs], Ys, I).
intersecao([X|Xs], [X|Ys], [X|I]) :-
    intersecao(Xs, Ys, I).

% diferenca(+A, +B, -D): A \ B (os elementos de A que não estão em B).
diferenca([], _, []) :- !.
diferenca(A, [], A) :- !.
diferenca([X|Xs], [Y|Ys], D) :-
    X @< Y, !,
    D = [X|R],
    diferenca(Xs, [Y|Ys], R).
diferenca([X|Xs], [Y|Ys], D) :-
    Y @< X, !,
    diferenca([X|Xs], Ys, D).
diferenca([_|Xs], [_|Ys], D) :-
    diferenca(Xs, Ys, D).

% subconjunto(+A, +B): A ⊆ B.
subconjunto([], _) :- !.
subconjunto([X|Xs], B) :-
    memberchk(X, B),
    subconjunto(Xs, B).

% conjunto_igual(+A, +B): A = B (axioma da extensão).
conjunto_igual(A, B) :-
    sort(A, SA),
    sort(B, SB),
    SA == SB.

% ---------- Produto cartesiano e conjunto das partes ----------

% produto_cartesiano(+A, +B, -P): A × B, os pares (a, b).
produto_cartesiano(A, B, P) :-
    findall((X, Y), (member(X, A), member(Y, B)), P0),
    sort(P0, P).

% potencia(+A, -P): P(A), o conjunto de todos os subconjuntos de A.
% |P(A)| = 2^|A|.
potencia([], [[]]) :- !.
potencia([X|Xs], P) :-
    potencia(Xs, P0),
    findall([X|S], member(S, P0), P1),
    append(P0, P1, P).

% separacao(+A, :Pred, -S): {x ∈ A | Pred(x)} (axioma da separação).
separacao(A, Pred, S) :-
    include(Pred, A, S).

% cardinalidade(+A, -N): |A|.
cardinalidade(A, N) :-
    length(A, N).

% ---------- Ordinais de von Neumann ----------

% von_neumann(+N, -Ordinal): 0 = ∅, 1 = {∅}, 2 = {∅, {∅}}, ...
% n+1 = n ∪ {n}.
von_neumann(0, []) :- !.
von_neumann(N, S) :-
    N > 0,
    N1 is N - 1,
    von_neumann(N1, S1),
    append(S1, [S1], S).

% ---------- Cantor ----------

% diagonal_cantor(+F, -D): dada uma enumeração F = [f(0), f(1), ...]
% de subconjuntos de N, D = {n | n ∉ f(n)} é o conjunto diagonal:
% D não aparece em F, logo não há bijeção N -> P(N).
diagonal_cantor(F, D) :-
    findall(I, (nth0(I, F, Fi), \+ memberchk(I, Fi)), D).

% ---------- Enumerabilidade de Q ----------

% racionais(+N, -Lista): os N primeiros racionais na enumeração por
% soma crescente s = |p| + q, com mdc(|p|, q) = 1. Todo racional
% aparece exatamente uma vez: Q é enumerável.
racionais(N, Lista) :-
    N >= 0,
    racionais_ate(1, N, [], Todos),
    length(Prefixo, N),
    append(Prefixo, _, Todos),
    Lista = Prefixo.

racionais_ate(_, 0, Acc, Acc) :- !.
racionais_ate(S, N, Acc, Todos) :-
    findall(frac(P, Q),
            ( NegS is -S,
              between(NegS, S, P),
              between(1, S, Q),
              S =:= abs(P) + Q,
              gcd(abs(P), Q) =:= 1 ),
            Fs),
    append(Acc, Fs, Acc2),
    length(Acc2, L),
    ( L >= N ->
        Todos = Acc2
    ; S1 is S + 1,
      racionais_ate(S1, N, Acc2, Todos)
    ).

% ---------- Hierarquia dos alephs (didático) ----------

% aleph_descricao(+N, -Texto): descrição do aleph N.
aleph_descricao(0, 'ℵ₀ = |N| — o menor infinito, enumerável') :- !.
aleph_descricao(1, 'ℵ₁ = |P(N)| = |R| — o contínuo (hipótese do contínuo, didático)') :- !.
aleph_descricao(N, Texto) :-
    N > 1,
    format(atom(Texto),
           'ℵ~w = |P^~w(N)| — a potência iterada ~w vezes de N',
           [N, N, N]).
