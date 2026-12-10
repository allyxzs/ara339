:- encoding(utf8).
% funcoes.pl — relações e funções entre conjuntos.
% ARA 339 — Teoria dos Conjuntos, por allyxzs.
% Uma relação é uma lista de pares (X, Y). Uma função é uma relação
% em que cada elemento do domínio aparece no máximo uma vez.

:- module(funcoes, [
    relacao_dominio/2,
    relacao_imagem/2,
    relacao_inversa/2,
    eh_funcao/1,
    injetiva/1,
    sobrejetiva/2,
    bijetiva/3,
    imagem_de/3,
    inversa_de/3
]).

% relacao_dominio(+R, -D): o domínio de uma relação.
relacao_dominio(R, D) :-
    findall(X, member((X, _), R), Xs),
    sort(Xs, D).

% relacao_imagem(+R, -I): a imagem de uma relação.
relacao_imagem(R, I) :-
    findall(Y, member((_, Y), R), Ys),
    sort(Ys, I).

% relacao_inversa(+R, -Inv): a relação inversa, com os pares trocados.
relacao_inversa(R, Inv) :-
    findall((Y, X), member((X, Y), R), Inv0),
    sort(Inv0, Inv).

% eh_funcao(+R): R é função (cada x tem no máximo uma imagem).
eh_funcao(R) :-
    findall(X, member((X, _), R), Xs),
    sort(Xs, XsOrd),
    length(Xs, N),
    length(XsOrd, N).

% injetiva(+R): imagens distintas para x distintos.
injetiva(R) :-
    findall(Y, member((_, Y), R), Ys),
    sort(Ys, YsOrd),
    length(Ys, N),
    length(YsOrd, N).

% sobrejetiva(+R, +Codominio): a imagem cobre todo o codomínio.
sobrejetiva(R, Codominio) :-
    relacao_imagem(R, I),
    sort(Codominio, C),
    I == C.

% bijetiva(+R, +Dominio, +Codominio): função injetiva e sobrejetiva.
bijetiva(R, Dominio, Codominio) :-
    eh_funcao(R),
    injetiva(R),
    sobrejetiva(R, Codominio),
    relacao_dominio(R, D),
    sort(Dominio, D).

% imagem_de(+R, +X, -Y): a imagem de X por R (R deve ser função).
imagem_de(R, X, Y) :-
    member((X, Y), R).

% inversa_de(+R, +Y, -X): a pré-imagem de Y por R.
inversa_de(R, Y, X) :-
    member((X, Y), R).
