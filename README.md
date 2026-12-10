# ARA 339 — Teoria dos Conjuntos

![ARA 339](assets/logo.svg)

> **“Tudo começa com o vazio.”**

Agente de **teoria dos conjuntos** em **Prolog**, por [allyxzs](https://github.com/allyxzs).
Os fundamentos ZFC, as operações, as relações e funções, os ordinais
de von Neumann, o teorema de Cantor e a hierarquia dos alephs — tudo
em SWI-Prolog puro, sem nenhum pacote externo.

![Demo](assets/demo.gif)

![Print](assets/print.png)

## O que é teoria dos conjuntos?

A teoria dos conjuntos é o **alicerce da matemática**: quase tudo —
números, funções, espaços, estruturas — pode ser construído a partir
de conjuntos. Um **conjunto** é uma coleção de objetos distintos, e
duas regras bastam para começar: o **axioma da extensão** (dois
conjuntos são iguais quando têm os mesmos elementos) e o **conjunto
vazio** `∅`, que não tem elemento nenhum.

Este agente trabalha com cinco ideias:

1. **Fundamentos ZFC (didático)** — o vazio, os pares, a união, o
   conjunto das partes, a separação e a extensão; os paradoxos de
   Russell e do barbeiro, que mostram por que a compreensão irrestrita
   não funciona.
2. **Operações** — união, interseção, diferença, produto cartesiano,
   conjunto das partes, relações e funções (injetiva, sobrejetiva,
   bijetiva), imagem e inversa.
3. **Ordinais e cardinais** — os naturais de von Neumann (`0 = ∅`,
   `1 = {∅}`, `2 = {∅, {∅}}`, ...), o teorema de Cantor
   (`|P(A)| > |A|`), a enumerabilidade de `Q` e `|R| > |N|`.
4. **A hierarquia dos alephs** — `ℵ₀ = |N|`, `ℵ₁ = |P(N)| = |R|`
   (hipótese do contínuo, didático), `ℵ₂ = |P(P(N))|`, ...
5. **O infinito, contado** — diagonal de Cantor, enumeração dos
   racionais e o argumento diagonal sobre sequências binárias.

## Instalação

Pré-requisitos: **SWI-Prolog** e **Python 3 com PIL**
(só para regenerar os GIFs).

```bash
sudo apt install swi-prolog
git clone https://github.com/allyxzs/ara339.git
cd ara339
make build
```

## Uso

```bash
./bin/ara339 --version
./bin/ara339 demo
```

### CLI

| Comando | O que faz |
|---|---|
| `demo` | Mostra a demonstração do ARA 339 |
| `--version` | Mostra a versão (`ARA 339 1.0.0`) |
| `operacao <op> <a> <b>` | `uniao`, `intersecao`, `diferenca` ou `produto` entre dois conjuntos |
| `potencia <a>` | O conjunto das partes de um conjunto |
| `funcao <r> <d> <c>` | Verifica se uma relação é função, injetiva, sobrejetiva e bijetiva |
| `cardinal <tipo> ...` | `conjunto`, `potencia`, `aleph`, `cantor` ou `racionais` |
| `serve [--port 3390]` | Sobe o servidor web local |

Os conjuntos são escritos como termos Prolog: `"[a,b,c]"`,
`"[(a,1),(b,2)]"`.

### Exemplos

```bash
./bin/ara339 operacao uniao "[a,b]" "[b,c]"
./bin/ara339 operacao produto "[a,b]" "[1,2]"
./bin/ara339 potencia "[a,b,c]"
./bin/ara339 funcao "[(a,1),(b,2)]" "[a,b]" "[1,2]"
./bin/ara339 cardinal potencia "[a,b,c]"
./bin/ara339 cardinal aleph 1
./bin/ara339 cardinal cantor
./bin/ara339 cardinal racionais 8
./bin/ara339 serve --port 3390
```

## Demonstração

```
ARA 339 — Teoria dos Conjuntos
Tudo começa com o vazio.
== Fundamentos ==
∅ = []
0 = ∅, 1 = {∅}, 2 = {∅, {∅}}
{a,b} ∪ {b,c} = [a,b,c]
{a,b} ∩ {b,c} = [b]
{a,b,c} \ {b} = [a,c]
{a,b} ⊆ {a,b,c}: sim
== Conjunto das partes ==
P({a,b,c}) tem 8 elementos
P(∅) = [[]]
{a} ∈ P({a,b}): sim
== Relações e funções ==
f = [(a,1),(b,2)] é função: sim
f é injetiva: sim; sobrejetiva em [1,2]: sim; bijetiva: sim
== Ordinais de von Neumann ==
0 = [], 1 = [[]], 2 = [[],[[]]], 3 = [[],[[]],[[],[[]]]]
== Cantor ==
|P({a,b,c})| = 8 > |{a,b,c}| = 3
Diagonal de f = [[1],[0,1],[0]]: D = [0,2]
Q é enumerável: 0, -1, 1, -2, -1/2, 1/2, 2, -3
|R| > |N|: a diagonal binária de [[0,1],[1,0]] é [1,1]
== Alephs ==
ℵ₀ = |N| — o menor infinito, enumerável
ℵ₁ = |P(N)| = |R| — o contínuo (hipótese do contínuo, didático)
ℵ2 = |P^2(N)| — a potência iterada 2 vezes de N
```

## A matemática, passo a passo

### 1. Fundamentos: o vazio e a extensão

Tudo começa com `∅`, o conjunto sem elementos. A partir dele, a
teoria constrói o resto: `{∅}` tem um elemento, `{∅, {∅}}` tem dois,
e assim por diante. O **axioma da extensão** diz que um conjunto é
determinado pelos seus elementos: `A = B` se, e somente se, todo
elemento de `A` está em `B` e vice-versa. Não há "rótulo" nem ordem
— `[b, a]` e `[a, b]` são o mesmo conjunto.

Os paradoxos mostram o limite da ideia ingênua de "o conjunto de
todos os x tais que ...":

- **Paradoxo de Russell**: seja `R = {x | x ∉ x}`. Se `R ∈ R`, então
  `R ∉ R` pela definição; se `R ∉ R`, então `R ∈ R`. Contradição.
  A saída de ZFC é o **axioma da separação**: só se pode separar
  dentro de um conjunto já existente, `{x ∈ A | P(x)}` — nunca
  "todos os x".
- **Paradoxo do barbeiro**: o barbeiro barbeia exatamente os homens
  que não se barbeiam. Quem barbeia o barbeiro? É a mesma
  contradição, vestida de aldeia.

### 2. Operações: juntar, cortar e multiplicar

As operações básicas, todas com a forma canônica de lista ordenada
sem repetições:

| Operação | Símbolo | Exemplo |
|---|---|---|
| União | `A ∪ B` | `{a,b} ∪ {b,c} = {a,b,c}` |
| Interseção | `A ∩ B` | `{a,b} ∩ {b,c} = {b}` |
| Diferença | `A \ B` | `{a,b,c} \ {b} = {a,c}` |
| Produto cartesiano | `A × B` | `{a,b} × {1,2} = {(a,1),(a,2),(b,1),(b,2)}` |
| Conjunto das partes | `P(A)` | `P({a,b}) = {∅,{a},{b},{a,b}}` |

O **conjunto das partes** `P(A)` reúne todos os subconjuntos de `A`.
Se `|A| = n`, então `|P(A)| = 2^n`: cada elemento pode estar dentro
ou fora de um subconjunto, e são `n` escolhas binárias independentes.
Para `{a, b, c}`: `2³ = 8` subconjuntos.

### 3. Relações e funções: setas entre conjuntos

Uma **relação** é um conjunto de pares ordenados. Uma **função** é
uma relação em que cada elemento do domínio tem **no máximo uma**
imagem. A partir daí:

- **Injetiva**: imagens distintas para elementos distintos
  (`f(x) = f(y)` implica `x = y`).
- **Sobrejetiva**: a imagem cobre todo o codomínio.
- **Bijetiva**: injetiva e sobrejetiva — uma correspondência
  perfeita, um a um, entre domínio e codomínio.

Exemplo verificado pelo agente: `f = [(a,1),(b,2)]` é função,
injetiva, sobrejetiva em `[1,2]` e, portanto, bijetiva entre
`[a,b]` e `[1,2]`. Já `[(a,1),(b,1)]` é função mas não é injetiva,
e `[(a,1),(a,2)]` nem função é.

### 4. Ordinais de von Neumann: os números são conjuntos

Von Neumann construiu os naturais **dentro** da teoria dos
conjuntos, sem precisar de mais nada:

```
0 = ∅
1 = {∅} = {0}
2 = {∅, {∅}} = {0, 1}
3 = {∅, {∅}, {∅, {∅}}} = {0, 1, 2}
```

A regra é `n+1 = n ∪ {n}`: cada número é o conjunto de todos os
números menores que ele. Por isso `|n| = n` — o ordinal `3` tem
exatamente 3 elementos. O agente verifica essa construção até o
ordinal que você pedir.

### 5. Cantor: há infinitos maiores que outros

O **teorema de Cantor** diz que nenhum conjunto é bijetivo com o
seu conjunto das partes: `|P(A)| > |A|`, sempre. A prova é o
**argumento diagonal**: suponha uma enumeração `f(0), f(1), ...`
de todos os subconjuntos de `N` e forme

```
D = {n | n ∉ f(n)}
```

Se `D = f(k)` para algum `k`, então `k ∈ D` se, e somente se,
`k ∉ f(k) = D` — contradição. Logo `D` não está na enumeração, e
não há bijeção `N → P(N)`.

Exemplo concreto do agente: para a enumeração
`f = [[1], [0,1], [0]]`, a diagonal é `D = [0, 2]`
(`0 ∉ {1}`, `1 ∈ {0,1}`, `2 ∉ {0}`).

Duas consequências famosas:

- **Q é enumerável**: os racionais podem ser listados, um a um,
  ordenando as frações `p/q` (com `mdc(|p|, q) = 1`) pela soma
  `|p| + q`. Os 8 primeiros: `0, -1, 1, -2, -1/2, 1/2, 2, -3`.
- **|R| > |N|**: os reais não cabem numa lista. Escreva os reais
  de `[0,1]` em binário, um por linha, e troque o bit da diagonal:
  a sequência obtida difere de todas as linhas. Para
  `[[0,1],[1,0]]`, a diagonal é `[1,1]`.

### 6. Alephs: a escada dos infinitos

Cantor mostrou que há uma hierarquia infinita de tamanhos
infinitos. Os **alephs** a nomeiam:

| Aleph | Tamanho | O que é |
|---|---|---|
| `ℵ₀` | `\|N\|` | O menor infinito, enumerável |
| `ℵ₁` | `\|P(N)\| = \|R\|` | O contínuo (hipótese do contínuo, didático) |
| `ℵ₂` | `\|P(P(N))\|` | A potência iterada 2 vezes de `N` |

Cada potência `P(...)` sobe um degrau: `|P(A)| > |A|` sempre, então
a escada nunca termina.

## API web

Suba o servidor e acesse `http://127.0.0.1:3390/`:

```bash
./bin/ara339 serve --port 3390
```

| Rota | O que devolve |
|---|---|
| `GET /` | Página inicial com os diagramas de Venn |
| `GET /api/operacao?op=uniao&a=a,b&b=b,c` | União, interseção, diferença ou produto |
| `GET /api/potencia?conjunto=a,b,c` | O conjunto das partes |
| `GET /api/cardinal?tipo=aleph&n=1` | Cardinais: `conjunto`, `potencia`, `aleph`, `cantor` ou `racionais` |
| `GET /api/grafico.svg` | Os diagramas de Venn em SVG |

Contrato de erros: **400** sem parâmetro ou com parâmetro inválido,
**404** rota desconhecida, **405** método diferente de GET.

Exemplos com `curl`:

```bash
curl "http://127.0.0.1:3390/api/operacao?op=uniao&a=a,b&b=b,c"
curl "http://127.0.0.1:3390/api/potencia?conjunto=a,b,c"
curl "http://127.0.0.1:3390/api/cardinal?tipo=aleph&n=1"
curl "http://127.0.0.1:3390/api/cardinal?tipo=racionais&n=8"
curl "http://127.0.0.1:3390/api/grafico.svg"
```

## Testes

```bash
make test
```

São **109 testes**, cobrindo operações de conjuntos, produto
cartesiano, conjunto das partes, separação, ordinais de von
Neumann, a diagonal de Cantor, a enumerabilidade de Q, os alephs,
relações e funções, o JSON, o despachante web, o SVG gerado e o demo.

## Estrutura do projeto

```
ara339/
├── README.md
├── LICENSE
├── CHANGELOG.md
├── Makefile
├── .gitignore
├── .gitattributes
├── .github/workflows/ci.yml
├── src/
│   ├── main.pl                   # CLI
│   └── ara339/
│       ├── conjuntos.pl          # ZFC didático, operações, von Neumann, Cantor, Q, alephs
│       ├── funcoes.pl            # relações e funções
│       ├── cardinal.pl           # cardinais, diagonal binária
│       ├── demo.pl               # demonstração
│       ├── json_manual.pl        # JSON montado à mão
│       └── web.pl                # despachante e servidor (http_server)
├── tests/
│   └── test_ara339.pl            # 109 testes (plunit)
├── tools/
│   ├── make_gifs.py              # gera demo.gif e print.png (PIL)
│   └── gerar_svg.pl              # gera assets/grafico.svg
├── bin/
│   └── ara339                    # lançador
└── assets/
    ├── logo.svg
    ├── grafico.svg               # diagramas de Venn (gerado pelo projeto)
    ├── demo.gif
    └── print.png
```

## Limitações conhecidas

- A apresentação é **didática**: os axiomas ZFC são ilustrados com
  conjuntos finitos; o infinito aparece via enumerações, diagonais
  e descrições, não como objetos infinitos de fato.
- Os conjuntos são listas ordenadas sem repetições; elementos
  precisam ter ordem padrão de Prolog (`@<`) bem definida.
- A enumeração de Q usa frações com `mdc(|p|, q) = 1` e soma
  `|p| + q` crescente; a prova de que todo racional aparece é a
  unicidade da fração irredutível.
- A igualdade `ℵ₁ = |R|` assume a **hipótese do contínuo** e é
  apresentada como didática, não como teorema de ZFC.
- O servidor web é sequencial e escuta apenas em `127.0.0.1`.
- `demo.gif` e `print.png` são terminais simulados com PIL, com o
  texto real da saída do demo.

## Licença

MIT — veja [LICENSE](LICENSE).
