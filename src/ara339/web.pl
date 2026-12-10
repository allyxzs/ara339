:- encoding(utf8).
% web.pl — despachante HTTP puro + servidor com library(http/http_server).
% ARA 339 — Teoria dos Conjuntos, por allyxzs.
% O despachante `responder` é puro e testável sem socket: recebe o
% método, o caminho e a tabela de consulta e devolve
% (status, tipo, corpo). O servidor escuta apenas em 127.0.0.1
% (a opção `port('127.0.0.1':Porta)` de http_server restringe a
% interface de loopback; não há opção `bind` no SWI-Prolog 9.0.4).

:- module(web, [
    grafico_svg_texto/1,
    responder/6,
    servir/1
]).

:- use_module(library(http/http_server)).
:- use_module(conjuntos).
:- use_module(funcoes).
:- use_module(cardinal).
:- use_module('json_manual.pl').

% ---------- Gráfico SVG (diagramas de Venn, gerado pelo projeto) ----------

% grafico_svg_texto(-SVG): o SVG é CONSTRUÍDO À MÃO em código
% (strings + aritmética), sem biblioteca gráfica: a saída de
% dispositivos gráficos varia entre versões e quebraria o teste
% de igualdade byte a byte do CI.
grafico_svg_texto(SVG) :-
    Linhas = [
        '<?xml version="1.0" encoding="UTF-8"?>',
        '<svg xmlns="http://www.w3.org/2000/svg" width="640" height="400" viewBox="0 0 640 400">',
        '<rect width="640" height="400" fill="#ffffff"/>',
        '<text x="320" y="34" font-family="DejaVu Sans, sans-serif" font-size="20" text-anchor="middle" fill="#1a5276">Teoria dos Conjuntos — diagramas de Venn</text>',
        '<circle cx="250" cy="160" r="105" fill="#d6eaf8" fill-opacity="0.6" stroke="#1a5276" stroke-width="2"/>',
        '<circle cx="390" cy="160" r="105" fill="#f9e79f" fill-opacity="0.6" stroke="#b7950b" stroke-width="2"/>',
        '<circle cx="320" cy="270" r="105" fill="#d5f5e3" fill-opacity="0.6" stroke="#27ae60" stroke-width="2"/>',
        '<text x="195" y="110" font-family="DejaVu Sans, sans-serif" font-size="22" text-anchor="middle" fill="#1a5276">A</text>',
        '<text x="445" y="110" font-family="DejaVu Sans, sans-serif" font-size="22" text-anchor="middle" fill="#7d6608">B</text>',
        '<text x="320" y="355" font-family="DejaVu Sans, sans-serif" font-size="22" text-anchor="middle" fill="#1e8449">C</text>',
        '<text x="320" y="160" font-family="DejaVu Sans, sans-serif" font-size="16" text-anchor="middle" fill="#333333">A ∩ B</text>',
        '<text x="320" y="385" font-family="DejaVu Sans, sans-serif" font-size="14" text-anchor="middle" fill="#555555">P({a, b, c}) tem 8 elementos — |P(A)| = 2^|A|</text>',
        % O arquivo termina com quebra de linha (convenção POSIX): o editor
        % web do GitHub sempre salva assim, então o gerador emite igual.
        '</svg>'
    ],
    atomic_list_concat(Linhas, '\n', Meio),
    atom_concat(Meio, '\n', SVG).

% ---------- Utilidades de requisição ----------

% conjunto_de_texto(+Texto, -Conjunto): "a,b,c" -> [a, b, c].
conjunto_de_texto(Texto, Conjunto) :-
    split_string(Texto, ",", " ", Partes),
    maplist(atom_string, Atomos, Partes),
    sort(Atomos, Conjunto).

% query_ref(+Query, +Chave, -Valor): busca um parâmetro.
query_ref(Query, Chave, Valor) :-
    member(Chave=Valor, Query).

% elemento_json(+X, -Json): um elemento de conjunto em JSON
% (átomo vira string, número vira número).
elemento_json(X, Json) :-
    ( atom(X) -> json_string(X, Json)
    ; number(X) -> json_num(X, Json)
    ; term_to_atom(X, A), json_string(A, Json)
    ).

% conjunto_json(+Conjunto, -Json): ["a", "b", "c"] ou [0, 1, 2].
conjunto_json(Conjunto, Json) :-
    maplist(elemento_json, Conjunto, Partes),
    json_list(Partes, Json).

% par_json(+Par, -Json): (a, 1) -> ["a", 1].
par_json((X, Y), Json) :-
    elemento_json(X, JX),
    elemento_json(Y, JY),
    json_list([JX, JY], Json).

% frac_texto(+Frac, -Texto): frac(-1, 2) -> "-1/2"; frac(2, 1) -> "2".
frac_texto(frac(P, 1), Texto) :- !,
    format(atom(Texto), '~w', [P]).
frac_texto(frac(P, Q), Texto) :-
    format(atom(Texto), '~w/~w', [P, Q]).

% ---------- Páginas ----------

pagina_inicial(Corpo) :-
    Corpo = '<!DOCTYPE html>\n<html lang="pt-BR">\n<head>\n<meta charset="utf-8">\n<title>ARA 339 — Teoria dos Conjuntos</title>\n</head>\n<body>\n<h1>ARA 339 — Teoria dos Conjuntos</h1>\n<p><em>“Tudo começa com o vazio.”</em> — agente de teoria dos conjuntos em Prolog, por allyxzs.</p>\n<img src="/api/grafico.svg" alt="Diagramas de Venn" width="640" height="400">\n<h2>API</h2>\n<ul>\n<li><a href="/api/operacao?op=uniao&amp;a=a,b&amp;b=b,c">/api/operacao?op=uniao&amp;a=a,b&amp;b=b,c</a> — união, interseção, diferença ou produto</li>\n<li><a href="/api/potencia?conjunto=a,b,c">/api/potencia?conjunto=a,b,c</a> — conjunto das partes</li>\n<li><a href="/api/cardinal?tipo=aleph&amp;n=1">/api/cardinal?tipo=aleph&amp;n=1</a> — cardinais (conjunto, potencia, aleph, cantor, racionais)</li>\n<li><a href="/api/grafico.svg">/api/grafico.svg</a> — diagramas de Venn em SVG</li>\n</ul>\n</body>\n</html>'.

% ---------- API ----------

% operacao(+Op, +A, +B, -R): despacha a operação de conjuntos.
operacao(uniao, A, B, R) :- uniao(A, B, R).
operacao(intersecao, A, B, R) :- intersecao(A, B, R).
operacao(diferenca, A, B, R) :- diferenca(A, B, R).
operacao(produto, A, B, R) :- produto_cartesiano(A, B, R).

api_operacao(Query, Status, Tipo, Corpo) :-
    Tipo = 'application/json; charset=utf-8',
    ( \+ query_ref(Query, op, _) ->
        Status = 400,
        json_erro(400, 'parâmetro \'op\' obrigatório (uniao, intersecao, diferenca ou produto)', Corpo)
    ; \+ query_ref(Query, a, _) ->
        Status = 400,
        json_erro(400, 'parâmetro \'a\' obrigatório (ex.: a=a,b)', Corpo)
    ; \+ query_ref(Query, b, _) ->
        Status = 400,
        json_erro(400, 'parâmetro \'b\' obrigatório (ex.: b=b,c)', Corpo)
    ; query_ref(Query, op, Op),
      memberchk(Op, [uniao, intersecao, diferenca, produto]) ->
        query_ref(Query, a, ATxt),
        query_ref(Query, b, BTxt),
        conjunto_de_texto(ATxt, A),
        conjunto_de_texto(BTxt, B),
        operacao(Op, A, B, R),
        Status = 200,
        conjunto_json(A, JA),
        conjunto_json(B, JB),
        ( Op = produto ->
            maplist(par_json, R, RPartes),
            json_list(RPartes, JR)
        ; conjunto_json(R, JR)
        ),
        json_string(Op, JOp),
        json_ok(['op'-JOp, 'a'-JA, 'b'-JB, 'resultado'-JR], Corpo)
    ; Status = 400,
      json_erro(400, 'op desconhecida (use uniao, intersecao, diferenca ou produto)', Corpo)
    ).

api_potencia(Query, Status, Tipo, Corpo) :-
    Tipo = 'application/json; charset=utf-8',
    ( \+ query_ref(Query, conjunto, _) ->
        Status = 400,
        json_erro(400, 'parâmetro \'conjunto\' obrigatório (ex.: conjunto=a,b,c)', Corpo)
    ; query_ref(Query, conjunto, CTxt),
      conjunto_de_texto(CTxt, C),
      potencia(C, P),
      length(P, N),
      Status = 200,
      conjunto_json(C, JC),
      maplist(conjunto_json, P, PPartes),
      json_list(PPartes, JP),
      json_num(N, JN),
      json_ok(['conjunto'-JC, 'potencia'-JP, 'cardinalidade'-JN], Corpo)
    ).

api_cardinal(Query, Status, Tipo, Corpo) :-
    Tipo = 'application/json; charset=utf-8',
    ( \+ query_ref(Query, tipo, _) ->
        Status = 400,
        json_erro(400, 'parâmetro \'tipo\' obrigatório (conjunto, potencia, aleph, cantor ou racionais)', Corpo)
    ; query_ref(Query, tipo, TipoP),
      ( TipoP = conjunto ->
          ( \+ query_ref(Query, conjunto, _) ->
              Status = 400,
              json_erro(400, 'parâmetro \'conjunto\' obrigatório', Corpo)
          ; query_ref(Query, conjunto, CTxt),
            conjunto_de_texto(CTxt, C),
            cardinalidade(C, N),
            Status = 200,
            conjunto_json(C, JC),
            json_num(N, JN),
            json_string('conjunto', JT),
            json_ok(['tipo'-JT, 'conjunto'-JC, 'cardinalidade'-JN], Corpo)
          )
      ; TipoP = potencia ->
          ( \+ query_ref(Query, conjunto, _) ->
              Status = 400,
              json_erro(400, 'parâmetro \'conjunto\' obrigatório', Corpo)
          ; query_ref(Query, conjunto, CTxt),
            conjunto_de_texto(CTxt, C),
            cardinal_potencia(C, N),
            Status = 200,
            conjunto_json(C, JC),
            json_num(N, JN),
            json_string('potencia', JT),
            json_ok(['tipo'-JT, 'conjunto'-JC, 'cardinalidade'-JN], Corpo)
          )
      ; TipoP = aleph ->
          ( \+ query_ref(Query, n, _) ->
              Status = 400,
              json_erro(400, 'parâmetro \'n\' obrigatório (ex.: n=1)', Corpo)
          ; query_ref(Query, n, NTxt),
            ( atom_number(NTxt, N), integer(N), N >= 0 ->
                Status = 200,
                aleph_descricao(N, Desc),
                json_num(N, JN),
                json_string('aleph', JT),
                json_string(Desc, JD),
                json_ok(['tipo'-JT, 'n'-JN, 'descricao'-JD], Corpo)
            ; Status = 400,
              json_erro(400, 'n deve ser um inteiro maior ou igual a 0', Corpo)
            )
          )
      ; TipoP = cantor ->
          Status = 200,
          F = [[1], [0, 1], [0]],
          diagonal_cantor(F, D),
          maplist(conjunto_json, F, FPartes),
          json_list(FPartes, JF),
          conjunto_json(D, JD),
          json_string('cantor', JT),
          json_string('D = {n | n ∉ f(n)} não aparece na enumeração: |P(N)| > |N|', JC),
          json_ok(['tipo'-JT, 'enumeracao'-JF, 'diagonal'-JD, 'conclusao'-JC], Corpo)
      ; TipoP = racionais ->
          ( \+ query_ref(Query, n, _) ->
              Status = 400,
              json_erro(400, 'parâmetro \'n\' obrigatório (ex.: n=8)', Corpo)
          ; query_ref(Query, n, NTxt),
            ( atom_number(NTxt, N), integer(N), N >= 0 ->
                Status = 200,
                racionais(N, Rs),
                maplist(frac_texto, Rs, RTxts),
                maplist(json_string, RTxts, RPartes),
                json_list(RPartes, JR),
                json_num(N, JN),
                json_string('racionais', JT),
                json_ok(['tipo'-JT, 'n'-JN, 'racionais'-JR], Corpo)
            ; Status = 400,
              json_erro(400, 'n deve ser um inteiro maior ou igual a 0', Corpo)
            )
          )
      ; Status = 400,
        json_erro(400, 'tipo desconhecido (use conjunto, potencia, aleph, cantor ou racionais)', Corpo)
      )
    ).

% ---------- Despachante puro ----------

% responder(+Metodo, +Caminho, +Query, -Status, -Tipo, -Corpo).
responder(Metodo, _, _, 405, 'application/json; charset=utf-8', Corpo) :-
    Metodo \= 'GET', !,
    json_erro(405, 'método não permitido: use GET', Corpo).
responder('GET', '/', _, 200, 'text/html; charset=utf-8', Corpo) :- !,
    pagina_inicial(Corpo).
responder('GET', '/api/operacao', Query, Status, Tipo, Corpo) :- !,
    api_operacao(Query, Status, Tipo, Corpo).
responder('GET', '/api/potencia', Query, Status, Tipo, Corpo) :- !,
    api_potencia(Query, Status, Tipo, Corpo).
responder('GET', '/api/cardinal', Query, Status, Tipo, Corpo) :- !,
    api_cardinal(Query, Status, Tipo, Corpo).
responder('GET', '/api/grafico.svg', _, 200, 'image/svg+xml; charset=utf-8', Corpo) :- !,
    grafico_svg_texto(Corpo).
responder('GET', _, _, 404, 'application/json; charset=utf-8', Corpo) :-
    json_erro(404, 'rota desconhecida', Corpo).

% ---------- Servidor (só 127.0.0.1) ----------

razao_status(200, 'OK') :- !.
razao_status(400, 'Bad Request') :- !.
razao_status(404, 'Not Found') :- !.
razao_status(405, 'Method Not Allowed') :- !.
razao_status(_, 'OK').

% atender(+Request): manipulador do http_server. O servidor chama o
% manipulador com a requisição já parseada e espera cabeçalhos no
% estilo CGI (o wrapper http_wrapper gera a linha de status): um
% cabeçalho `Status:` para códigos diferentes de 200, `Content-type:`
% e `Content-length:`, linha em branco e o corpo. O método vem em
% minúsculas (`get`, `post`); o despachante puro usa maiúsculas.
atender(Request) :-
    memberchk(method(Method), Request),
    memberchk(path(Path), Request),
    ( memberchk(search(Search), Request) -> true ; Search = [] ),
    upcase_atom(Method, Metodo),
    responder(Metodo, Path, Search, Status, Tipo, Corpo),
    string_bytes(Corpo, Bytes, utf8),
    length(Bytes, Len),
    ( Status = 200 ->
        true
    ; razao_status(Status, Razao),
      format('Status: ~w ~w~n', [Status, Razao])
    ),
    format('Content-type: ~w~n', [Tipo]),
    format('Content-length: ~w~n~n', [Len]),
    format('~w', [Corpo]),
    flush_output.

servir(Porta) :-
    http_server(atender, [port('127.0.0.1':Porta)]),
    format('ARA 339 servindo em http://127.0.0.1:~w/ (Ctrl+C para parar)~n', [Porta]),
    flush_output,
    thread_get_message(_).
