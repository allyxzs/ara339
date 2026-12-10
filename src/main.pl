:- encoding(utf8).
% main.pl — CLI do ARA 339.
% ARA 339 — Teoria dos Conjuntos, por allyxzs.
% Uso: bin/ara339 <comando> [argumentos]
% Comandos: demo, --version, operacao, potencia, funcao, cardinal, serve.
% Uso inválido sai com código 1 e mensagem em português.

% Linguagem principal: Prolog.

:- use_module('ara339/conjuntos').
:- use_module('ara339/funcoes').
:- use_module('ara339/cardinal').
:- use_module('ara339/demo').
:- use_module('ara339/web').
:- use_module('ara339/json_manual').

versao('ARA 339 1.0.0').

uso :-
    format(user_error, 'Uso: bin/ara339 <comando> [argumentos]~n', []),
    format(user_error, '~n', []),
    format(user_error, 'Comandos:~n', []),
    format(user_error, '  demo                  mostra a demonstração do ARA 339~n', []),
    format(user_error, '  --version             mostra a versão~n', []),
    format(user_error, '  operacao <op> <a> <b>  uniao, intersecao, diferenca ou produto (ex.: operacao uniao "[a,b]" "[b,c]")~n', []),
    format(user_error, '  potencia <a>          conjunto das partes (ex.: potencia "[a,b,c]")~n', []),
    format(user_error, '  funcao <r> <d> <c>    verifica função/injetiva/sobrejetiva/bijetiva (ex.: funcao "[(a,1),(b,2)]" "[a,b]" "[1,2]")~n', []),
    format(user_error, '  cardinal <tipo> ...   conjunto, potencia, aleph, cantor ou racionais~n', []),
    format(user_error, '  serve [--port 3390]   sobe o servidor web local~n', []),
    format(user_error, '~n', []),
    format(user_error, 'Exemplo: bin/ara339 operacao uniao "[a,b]" "[b,c]"~n', []).

% ler_conjunto(+Texto, -Conjunto): "[a,b,c]" -> [a, b, c] canônico.
ler_conjunto(Texto, Conjunto) :-
    catch(read_term_from_atom(Texto, Termo, []),
          _,
          fail),
    is_list(Termo),
    sort(Termo, Conjunto).

% mostrar_conjunto(+Conjunto): escreve [a, b, c].
mostrar_conjunto(C) :-
    format('~w~n', [C]).

% ler_conjunto_ou_erro(+Texto, -Conjunto): lê ou aborta com erro em pt-BR.
ler_conjunto_ou_erro(Texto, Conjunto) :-
    ( ler_conjunto(Texto, Conjunto) ->
        true
    ; format(user_error, 'Erro: conjunto inválido: ~w (use "[a,b]").~n', [Texto]),
      halt(1)
    ).

cmd_operacao(Op, ATxt, BTxt) :-
    ( memberchk(Op, [uniao, intersecao, diferenca, produto]) ->
        true
    ; format(user_error, 'Erro: operação desconhecida: ~w (use uniao, intersecao, diferenca ou produto).~n', [Op]),
      halt(1)
    ),
    ler_conjunto_ou_erro(ATxt, A),
    ler_conjunto_ou_erro(BTxt, B),
    ( Op = uniao -> uniao(A, B, R)
    ; Op = intersecao -> intersecao(A, B, R)
    ; Op = diferenca -> diferenca(A, B, R)
    ; Op = produto -> produto_cartesiano(A, B, R)
    ),
    mostrar_conjunto(R).

cmd_potencia(ATxt) :-
    ler_conjunto_ou_erro(ATxt, A),
    potencia(A, P),
    length(P, N),
    format('P(~w) tem ~w elementos:~n', [A, N]),
    mostrar_conjunto(P).

cmd_funcao(RTxt, DTxt, CTxt) :-
    ( ler_conjunto(RTxt, R) ->
        true
    ; format(user_error, 'Erro: relação inválida: ~w (use "[(a,1),(b,2)]").~n', [RTxt]),
      halt(1)
    ),
    ler_conjunto_ou_erro(DTxt, D),
    ler_conjunto_ou_erro(CTxt, C),
    ( eh_funcao(R) -> F1 = sim ; F1 = não ),
    ( injetiva(R) -> F2 = sim ; F2 = não ),
    ( sobrejetiva(R, C) -> F3 = sim ; F3 = não ),
    ( bijetiva(R, D, C) -> F4 = sim ; F4 = não ),
    format('Relação ~w~n', [R]),
    format('é função: ~w~n', [F1]),
    format('injetiva: ~w~n', [F2]),
    format('sobrejetiva em ~w: ~w~n', [C, F3]),
    format('bijetiva: ~w~n', [F4]).

cmd_cardinal([conjunto, ATxt]) :-
    ler_conjunto_ou_erro(ATxt, A),
    cardinalidade(A, N),
    format('|~w| = ~w~n', [A, N]).
cmd_cardinal([potencia, ATxt]) :-
    ler_conjunto_ou_erro(ATxt, A),
    cardinal_potencia(A, N),
    format('|P(~w)| = ~w~n', [A, N]).
cmd_cardinal([aleph, NTxt]) :-
    ( atom_number(NTxt, N), integer(N), N >= 0 ->
        aleph_descricao(N, Desc),
        format('~w~n', [Desc])
    ; format(user_error, 'Erro: n deve ser um inteiro maior ou igual a 0.~n', []),
      halt(1)
    ).
cmd_cardinal([cantor]) :-
    F = [[1], [0, 1], [0]],
    diagonal_cantor(F, D),
    format('Enumeração f = ~w~n', [F]),
    format('Diagonal D = {n | n ∉ f(n)} = ~w~n', [D]),
    format('D não aparece na enumeração: |P(N)| > |N|~n', []).
cmd_cardinal([racionais, NTxt]) :-
    ( atom_number(NTxt, N), integer(N), N >= 0 ->
        racionais(N, Rs),
        maplist(frac_texto_cli, Rs, Txts),
        atomic_list_concat(Txts, ', ', Txt),
        format('Os ~w primeiros racionais: ~w~n', [N, Txt])
    ; format(user_error, 'Erro: n deve ser um inteiro maior ou igual a 0.~n', []),
      halt(1)
    ).
cmd_cardinal(_) :-
    format(user_error, 'Erro: cardinal precisa de um tipo: conjunto, potencia, aleph, cantor ou racionais.~n', []),
    halt(1).

frac_texto_cli(frac(P, 1), Texto) :- !,
    format(atom(Texto), '~w', [P]).
frac_texto_cli(frac(P, Q), Texto) :-
    format(atom(Texto), '~w/~w', [P, Q]).

cmd_serve(Args) :-
    cmd_serve_porta(Args, 3390).

cmd_serve_porta([], Porta) :- !, servir(Porta).
cmd_serve_porta(['--port', PTxt|Resto], _) :-
    !,
    ( atom_number(PTxt, P), integer(P), P > 0, P < 65536 ->
        cmd_serve_porta(Resto, P)
    ; format(user_error, 'Erro: porta inválida: ~w.~n', [PTxt]),
      halt(1)
    ).
cmd_serve_porta([Arg|_], _) :-
    format(user_error, 'Erro: argumento desconhecido para serve: ~w.~n', [Arg]),
    halt(1).

main :-
    set_stream(current_output, encoding(utf8)),
    current_prolog_flag(argv, Args),
    ( Args = [] ->
        uso, halt(1)
    ; Args = ['--version'|_] ->
        versao(V), format('~w~n', [V]), halt(0)
    ; Args = [demo|_] ->
        imprimir_demo, halt(0)
    ; Args = [operacao, Op, A, B|_] ->
        cmd_operacao(Op, A, B), halt(0)
    ; Args = [operacao|_] ->
        format(user_error, 'Erro: operacao precisa de <op> <a> <b>.~n', []),
        uso, halt(1)
    ; Args = [potencia, A|_] ->
        cmd_potencia(A), halt(0)
    ; Args = [potencia|_] ->
        format(user_error, 'Erro: potencia precisa de <a>.~n', []),
        uso, halt(1)
    ; Args = [funcao, R, D, C|_] ->
        cmd_funcao(R, D, C), halt(0)
    ; Args = [funcao|_] ->
        format(user_error, 'Erro: funcao precisa de <r> <d> <c>.~n', []),
        uso, halt(1)
    ; Args = [cardinal|Resto] ->
        cmd_cardinal(Resto), halt(0)
    ; Args = [serve|Resto] ->
        cmd_serve(Resto)
    ; Args = [Cmd|_] ->
        format(user_error, 'Erro: comando desconhecido: ~w.~n', [Cmd]),
        uso, halt(1)
    ).
