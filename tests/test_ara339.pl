:- encoding(utf8).
% test_ara339.pl — testes do ARA 339 (plunit).
% ARA 339 — Teoria dos Conjuntos, por allyxzs.
% Rode na raiz do projeto: swipl -q -s tests/test_ara339.pl -g "run_tests, halt(0)" -t halt(1)

:- use_module('../src/ara339/conjuntos').
:- use_module('../src/ara339/funcoes').
:- use_module('../src/ara339/cardinal').
:- use_module('../src/ara339/json_manual').
:- use_module('../src/ara339/web').
:- use_module('../src/ara339/demo').
:- use_module(library(plunit)).

% Predicados auxiliares para o teste de separação.
par(X) :- 0 is X mod 2.
impar(X) :- 1 is X mod 2.

:- begin_tests(ara339).

% ---------- Conjuntos: forma canônica e pertinência ----------

test(vazio) :-
    vazio([]).

test(conjunto_ordena_remove) :-
    conjunto([b, a, b], [a, b]).

test(conjunto_numeros) :-
    conjunto([3, 1, 2, 1], [1, 2, 3]).

test(pertence_sim) :-
    pertence(a, [a, b]).

test(pertence_nao) :-
    \+ pertence(c, [a, b]).

% ---------- Operações ----------

test(uniao) :-
    uniao([a, b], [b, c], [a, b, c]).

test(uniao_vazio) :-
    uniao([a], [], [a]).

test(uniao_vazio_esq) :-
    uniao([], [b, c], [b, c]).

test(uniao_numeros) :-
    uniao([1, 3], [2, 3], [1, 2, 3]).

test(intersecao) :-
    intersecao([a, b], [b, c], [b]).

test(intersecao_disjunta) :-
    intersecao([a], [b], []).

test(intersecao_igual) :-
    intersecao([a, b], [a, b], [a, b]).

test(diferenca) :-
    diferenca([a, b, c], [b], [a, c]).

test(diferenca_vazio) :-
    diferenca([a, b], [], [a, b]).

test(diferenca_tudo) :-
    diferenca([a, b], [a, b], []).

test(subconjunto_sim) :-
    subconjunto([a, b], [a, b, c]).

test(subconjunto_vazio) :-
    subconjunto([], [a]).

test(subconjunto_nao) :-
    \+ subconjunto([a, d], [a, b, c]).

test(igual_ordem_diferente) :-
    conjunto_igual([b, a], [a, b]).

test(igual_nao) :-
    \+ conjunto_igual([a], [a, b]).

% ---------- Produto cartesiano e potência ----------

test(produto) :-
    produto_cartesiano([a, b], [1, 2], [(a, 1), (a, 2), (b, 1), (b, 2)]).

test(produto_vazio) :-
    produto_cartesiano([], [1], []).

test(produto_unitario) :-
    produto_cartesiano([a], [1], [(a, 1)]).

test(potencia_vazio) :-
    potencia([], [[]]).

test(potencia_um) :-
    potencia([a], [[], [a]]).

test(potencia_dois) :-
    potencia([a, b], [[], [b], [a], [a, b]]).

test(potencia_tres_tamanho) :-
    potencia([a, b, c], P),
    length(P, 8).

test(potencia_quatro_tamanho) :-
    potencia([a, b, c, d], P),
    length(P, 16).

test(potencia_contem) :-
    potencia([a, b, c], P),
    memberchk([a, c], P),
    memberchk([], P),
    memberchk([a, b, c], P).

% ---------- Separação e cardinalidade ----------

test(separacao_pares) :-
    separacao([1, 2, 3, 4], par, [2, 4]).

test(separacao_impares) :-
    separacao([1, 2, 3], impar, [1, 3]).

test(cardinalidade) :-
    cardinalidade([a, b, c], 3).

test(cardinalidade_vazio) :-
    cardinalidade([], 0).

% ---------- Ordinais de von Neumann ----------

test(von_neumann_0) :-
    von_neumann(0, []).

test(von_neumann_1) :-
    von_neumann(1, [[]]).

test(von_neumann_2) :-
    von_neumann(2, [[], [[]]]).

test(von_neumann_3) :-
    von_neumann(3, [[], [[]], [[], [[]]]]).

test(von_neumann_5_tamanho) :-
    von_neumann(5, O),
    length(O, 5).

test(von_neumann_crescente) :-
    von_neumann(2, O2),
    von_neumann(3, O3),
    subconjunto(O2, O3).

% ---------- Cantor e enumerabilidade ----------

test(diagonal_cantor) :-
    diagonal_cantor([[1], [0, 1], [0]], [0, 2]).

test(diagonal_cantor_tudo) :-
    diagonal_cantor([[1], [0]], [0, 1]).

test(diagonal_cantor_vazio) :-
    diagonal_cantor([[0], [1]], []).

test(racionais_zero) :-
    racionais(0, []).

test(racionais_um) :-
    racionais(1, [frac(0, 1)]).

test(racionais_quatro) :-
    racionais(4, [frac(0, 1), frac(-1, 1), frac(1, 1), frac(-2, 1)]).

test(racionais_oito) :-
    racionais(8, [frac(0, 1), frac(-1, 1), frac(1, 1), frac(-2, 1),
                  frac(-1, 2), frac(1, 2), frac(2, 1), frac(-3, 1)]).

test(racionais_sem_repeticao) :-
    racionais(20, Rs),
    sort(Rs, RsOrd),
    length(Rs, 20),
    length(RsOrd, 20).

test(aleph_0) :-
    aleph_descricao(0, 'ℵ₀ = |N| — o menor infinito, enumerável').

test(aleph_1) :-
    aleph_descricao(1, 'ℵ₁ = |P(N)| = |R| — o contínuo (hipótese do contínuo, didático)').

test(aleph_2) :-
    aleph_descricao(2, 'ℵ2 = |P^2(N)| — a potência iterada 2 vezes de N').

% ---------- Relações e funções ----------

test(dominio) :-
    relacao_dominio([(a, 1), (b, 2), (a, 3)], [a, b]).

test(imagem) :-
    relacao_imagem([(a, 1), (b, 2), (a, 3)], [1, 2, 3]).

test(inversa) :-
    relacao_inversa([(a, 1), (b, 2)], [(1, a), (2, b)]).

test(eh_funcao_sim) :-
    eh_funcao([(a, 1), (b, 2)]).

test(eh_funcao_nao) :-
    \+ eh_funcao([(a, 1), (a, 2)]).

test(injetiva_sim) :-
    injetiva([(a, 1), (b, 2)]).

test(injetiva_nao) :-
    \+ injetiva([(a, 1), (b, 1)]).

test(sobrejetiva_sim) :-
    sobrejetiva([(a, 1), (b, 2)], [1, 2]).

test(sobrejetiva_nao) :-
    \+ sobrejetiva([(a, 1), (b, 2)], [1, 2, 3]).

test(bijetiva_sim) :-
    bijetiva([(a, 1), (b, 2)], [a, b], [1, 2]).

test(bijetiva_nao_injetiva) :-
    \+ bijetiva([(a, 1), (b, 1)], [a, b], [1, 2]).

test(bijetiva_nao_sobrejetiva) :-
    \+ bijetiva([(a, 1), (b, 2)], [a, b], [1, 2, 3]).

test(imagem_de) :-
    imagem_de([(a, 1), (b, 2)], a, 1).

test(inversa_de) :-
    inversa_de([(a, 1), (b, 2)], 2, b).

% ---------- Cardinais ----------

test(cardinal_potencia_tres) :-
    cardinal_potencia([a, b, c], 8).

test(cardinal_potencia_vazio) :-
    cardinal_potencia([], 1).

test(cantor_maior) :-
    cantor_maior([a, b], '|P(A)| = 4 > |A| = 2: nenhum conjunto é bijetivo com seu conjunto das partes').

test(diagonal_binaria) :-
    diagonal_binaria([[0, 1], [1, 0]], [1, 1]).

test(diagonal_binaria_tres) :-
    diagonal_binaria([[0, 0, 0], [1, 1, 1], [0, 1, 0]], [1, 0, 1]).

test(enumeravel_q) :-
    enumeravel_q(5).

% ---------- JSON ----------

test(json_escape_aspas) :-
    json_escape('a"b', 'a\\"b').

test(json_escape_barra) :-
    json_escape('a\\b', 'a\\\\b').

test(json_escape_nova_linha) :-
    json_escape('a\nb', 'a\\nb').

test(json_string) :-
    json_string('ola', '"ola"').

test(json_num) :-
    json_num(3, '3').

test(json_bool_true) :-
    json_bool(true, 'true').

test(json_bool_false) :-
    json_bool(false, 'false').

test(json_list) :-
    json_list(['"a"', '"b"'], '["a", "b"]').

test(json_obj) :-
    json_obj(['a'-'1'], '{"a": 1}').

test(json_ok) :-
    json_ok(['x'-'2'], '{"ok": true, "x": 2}').

test(json_erro) :-
    json_erro(400, 'ops', '{"ok": false, "erro": "ops"}').

% ---------- Web: despachante ----------

test(web_home) :-
    responder('GET', '/', [], 200, 'text/html; charset=utf-8', Corpo),
    sub_atom(Corpo, _, _, _, 'ARA 339').

test(web_operacao_uniao) :-
    responder('GET', '/api/operacao', [op=uniao, a='a,b', b='b,c'], 200, _, Corpo),
    sub_atom(Corpo, _, _, _, '"resultado": ["a", "b", "c"]').

test(web_operacao_intersecao) :-
    responder('GET', '/api/operacao', [op=intersecao, a='a,b', b='b,c'], 200, _, Corpo),
    sub_atom(Corpo, _, _, _, '"resultado": ["b"]').

test(web_operacao_diferenca) :-
    responder('GET', '/api/operacao', [op=diferenca, a='a,b,c', b='b'], 200, _, Corpo),
    sub_atom(Corpo, _, _, _, '"resultado": ["a", "c"]').

test(web_operacao_produto) :-
    responder('GET', '/api/operacao', [op=produto, a='a,b', b='1,2'], 200, _, Corpo),
    sub_atom(Corpo, _, _, _, '"resultado": [["a", "1"], ["a", "2"], ["b", "1"], ["b", "2"]]').
    % Os elementos chegam como texto na API, então "1" e "2" são strings.
test(web_operacao_sem_op) :-
    responder('GET', '/api/operacao', [a='a,b', b='b,c'], 400, _, _).

test(web_operacao_sem_a) :-
    responder('GET', '/api/operacao', [op=uniao, b='b,c'], 400, _, _).

test(web_operacao_op_invalida) :-
    responder('GET', '/api/operacao', [op=soma, a='a', b='b'], 400, _, _).

test(web_potencia) :-
    responder('GET', '/api/potencia', [conjunto='a,b'], 200, _, Corpo),
    sub_atom(Corpo, _, _, _, '"cardinalidade": 4').

test(web_potencia_sem_conjunto) :-
    responder('GET', '/api/potencia', [], 400, _, _).

test(web_cardinal_conjunto) :-
    responder('GET', '/api/cardinal', [tipo=conjunto, conjunto='a,b,c'], 200, _, Corpo),
    sub_atom(Corpo, _, _, _, '"cardinalidade": 3').

test(web_cardinal_potencia) :-
    responder('GET', '/api/cardinal', [tipo=potencia, conjunto='a,b'], 200, _, Corpo),
    sub_atom(Corpo, _, _, _, '"cardinalidade": 4').

test(web_cardinal_aleph) :-
    responder('GET', '/api/cardinal', [tipo=aleph, n='0'], 200, _, Corpo),
    sub_atom(Corpo, _, _, _, 'ℵ₀').

test(web_cardinal_aleph_sem_n) :-
    responder('GET', '/api/cardinal', [tipo=aleph], 400, _, _).

test(web_cardinal_aleph_negativo) :-
    responder('GET', '/api/cardinal', [tipo=aleph, n='-1'], 400, _, _).

test(web_cardinal_cantor) :-
    responder('GET', '/api/cardinal', [tipo=cantor], 200, _, Corpo),
    sub_atom(Corpo, _, _, _, '"diagonal": [0, 2]').

test(web_cardinal_racionais) :-
    responder('GET', '/api/cardinal', [tipo=racionais, n='4'], 200, _, Corpo),
    sub_atom(Corpo, _, _, _, '"racionais": ["0", "-1", "1", "-2"]').

test(web_cardinal_racionais_invalido) :-
    responder('GET', '/api/cardinal', [tipo=racionais, n='abc'], 400, _, _).

test(web_cardinal_tipo_invalido) :-
    responder('GET', '/api/cardinal', [tipo=xyz], 400, _, _).

test(web_cardinal_sem_tipo) :-
    responder('GET', '/api/cardinal', [], 400, _, _).

test(web_grafico) :-
    responder('GET', '/api/grafico.svg', [], 200, 'image/svg+xml; charset=utf-8', Corpo),
    sub_atom(Corpo, _, _, _, '<svg xmlns'),
    sub_atom(Corpo, _, _, _, '</svg>').

test(web_404) :-
    responder('GET', '/nao-existe', [], 404, _, Corpo),
    sub_atom(Corpo, _, _, _, '"ok": false').

test(web_405_home) :-
    responder('POST', '/', [], 405, _, Corpo),
    sub_atom(Corpo, _, _, _, '"ok": false').

test(web_405_api) :-
    responder('POST', '/api/operacao', [op=uniao, a='a', b='b'], 405, _, _).

% ---------- SVG gerado ----------

test(svg_termina_com_quebra) :-
    grafico_svg_texto(SVG),
    atom_concat(_, '</svg>\n', SVG).

test(svg_arquivo_igual_gerador) :-
    grafico_svg_texto(SVG),
    setup_call_cleanup(
        open('assets/grafico.svg', read, In, [encoding(utf8)]),
        read_string(In, _, Conteudo),
        close(In)),
    atom_string(SVG, SVGStr),
    Conteudo == SVGStr.

% ---------- Demo ----------

test(demo_deterministico) :-
    with_output_to(atom(A1), imprimir_demo),
    with_output_to(atom(A2), imprimir_demo),
    A1 == A2.

test(demo_contem_cantor) :-
    with_output_to(atom(A), imprimir_demo),
    sub_atom(A, _, _, _, '|P({a,b,c})| = 8 > |{a,b,c}| = 3').

:- end_tests(ara339).
