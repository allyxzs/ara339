:- encoding(utf8).
% json_manual.pl — JSON montado à mão, sem pacotes externos.
% ARA 339 — Teoria dos Conjuntos, por allyxzs.

:- module(json_manual, [
    json_escape/2,
    json_string/2,
    json_num/2,
    json_bool/2,
    json_list/2,
    json_obj/2,
    json_ok/2,
    json_erro/3
]).

% json_escape(+AtomOuString, -Escapado): escapa uma string para JSON.
json_escape(S, Escapado) :-
    atom_string(A, S),
    atom_chars(A, Chars),
    maplist(escapa_char, Chars, Escapados),
    atomic_list_concat(Escapados, Escapado).

escapa_char('"', '\\"') :- !.
escapa_char('\\', '\\\\') :- !.
escapa_char('\n', '\\n') :- !.
escapa_char('\r', '\\r') :- !.
escapa_char('\t', '\\t') :- !.
escapa_char(C, C).

% json_string(+S, -Json): "texto" com aspas e escapes.
json_string(S, Json) :-
    json_escape(S, E),
    format(atom(Json), '"~w"', [E]).

% json_num(+N, -Json): número em JSON.
json_num(N, Json) :-
    ( integer(N) ->
        format(atom(Json), '~w', [N])
    ; number(N) ->
        format(atom(Json), '~w', [N])
    ; throw(error(nao_e_numero(N), json_num/2))
    ).

% json_bool(+B, -Json): true/false.
json_bool(true, 'true') :- !.
json_bool(false, 'false') :- !.
json_bool(_, 'false').

% json_list(+Xs, -Json): [a, b, c] com os elementos já em JSON.
json_list(Xs, Json) :-
    atomic_list_concat(Xs, ', ', Meio),
    format(atom(Json), '[~w]', [Meio]).

% json_obj(+Pares, -Json): Pares é uma lista Chave-ValorJson.
json_obj(Pares, Json) :-
    maplist(par_json, Pares, Partes),
    atomic_list_concat(Partes, ', ', Meio),
    format(atom(Json), '{~w}', [Meio]).

par_json(Chave-Valor, Parte) :-
    json_string(Chave, CJ),
    format(atom(Parte), '~w: ~w', [CJ, Valor]).

% json_ok(+Pares, -Json): {"ok": true, ...}.
json_ok(Pares, Json) :-
    json_obj(['ok'-'true'|Pares], Json).

% json_erro(+Status, +Mensagem, -Json): {"ok": false, "erro": "..."}.
% O Status é devolvido pelo despachante junto com o JSON.
json_erro(_Status, Mensagem, Json) :-
    json_string(Mensagem, MJ),
    json_obj(['ok'-'false', 'erro'-MJ], Json).
