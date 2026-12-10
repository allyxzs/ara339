:- encoding(utf8).
% gerar_svg.pl — gera assets/grafico.svg com o gerador do projeto.
% ARA 339 — Teoria dos Conjuntos, por allyxzs.
% Rode na raiz do projeto: swipl -q -s tools/gerar_svg.pl -g main -t halt
% O arquivo termina com quebra de linha (o gerador emite igual).

:- use_module('../src/ara339/web').

main :-
    grafico_svg_texto(SVG),
    open('assets/grafico.svg', write, Out, [encoding(utf8)]),
    format(Out, '~s', [SVG]),
    close(Out),
    halt(0).
