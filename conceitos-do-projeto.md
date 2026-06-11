# Conceitos do projeto — grafos, do vocabulário ao código

Este documento explica **o vocabulário de grafos** usado no desafio e **por que cada
escolha foi feita**, sempre apontando *o que representa o quê* no código. A ideia é
servir de roteiro para entender (e apresentar) o projeto.

> Cenário: um **gerenciador de tarefas com dependências** (um Kanban). As tarefas só
> podem começar depois que os seus pré-requisitos terminam. O app mostra, em **ondas**,
> a ordem válida de execução — isso é uma **ordenação topológica**.

---

## 1. Grafo, vértice, aresta

Um **grafo** é só duas coisas: um conjunto de **vértices** (os "pontos") e um conjunto
de **arestas** (as "ligações" entre os pontos). É um modelo matemático para representar
"coisas" e "relações entre coisas".

No projeto a tradução é direta:

| Mundo real                          | Conceito de grafo | No código                          |
| ----------------------------------- | ----------------- | ---------------------------------- |
| Uma tarefa ("Backend API")          | **vértice**       | `Task` — `app/models/task.rb`      |
| "X precisa terminar antes de Y"     | **aresta**        | `Dependency` — `app/models/dependency.rb` |

- **Vértice (`Task`)**: tem um `name` e um `status` (`todo` / `doing` / `done`).
- **Aresta (`Dependency`)**: liga dois vértices, guardando `blocker_id` e `blocked_id`.

---

## 2. Dígrafo (grafo direcionado) — e por que precisamos dele

Uma aresta pode ser:

- **Não-direcionada**: a relação vale nos dois sentidos. Ex.: amizade — "se sou seu
  amigo, você é meu". Não tem seta.
- **Direcionada**: a relação tem **sentido**, tem seta. Um grafo feito só de arestas
  direcionadas chama-se **dígrafo** (grafo dirigido).

**O projeto usa um dígrafo.** Cada `Dependency` é uma aresta direcionada `blocker → blocked`
(ver `app/models/dependency.rb`), que se lê: *"blocker precisa estar concluída antes de
blocked poder começar"*.

Por que direcionada e não comum? Porque **"A antes de B" não é o mesmo que "B antes de A"**.
A direção é justamente a informação que importa para ordenar tarefas. Inverter a seta
inverte o significado.

### DAG — Directed Acyclic Graph (grafo dirigido **acíclico**)

Um **ciclo** é um caminho que volta ao ponto de partida seguindo as setas
(`A → B → C → A`). Em dependências, um ciclo é um **absurdo lógico**: "A depende de B,
que depende de A" — nenhuma das duas pode começar.

Por isso o grafo de tarefas precisa ser um **DAG**: dirigido **e sem ciclos**. É essa
propriedade que torna a **ordenação topológica** possível. O projeto **impede ativamente**
a criação de ciclos (ver seção 6).

---

## 3. Como guardamos as arestas: lista × matriz de adjacência

O computador precisa armazenar "quem se liga a quem". Há duas formas clássicas. Suponha
5 tarefas (ids 1–5) com arestas `1→2`, `1→3`, `2→4`, `3→4`:

### Matriz de adjacência
Uma tabela N×N. A célula `[i][j]` vale 1 se existe aresta `i → j`, senão 0.

```
        para:  1  2  3  4  5
   de 1:        0  1  1  0  0
   de 2:        0  0  0  1  0
   de 3:        0  0  0  1  0
   de 4:        0  0  0  0  0
   de 5:        0  0  0  0  0
```

- ✅ Responde "existe aresta i→j?" **instantaneamente** (`O(1)`).
- ❌ Ocupa **N² células sempre**, quase todas zero quando há poucas arestas. Com 1000
  tarefas seriam 1.000.000 de células.

### Lista de adjacência ← **escolha do projeto**
Para cada vértice, guarda só a **lista dos vizinhos que ele aponta**:

```ruby
{ 1 => [2, 3],
  2 => [4],
  3 => [4],
  4 => [],
  5 => [] }
```

É exatamente o que vive em `app/models/graph.rb` (atributo `@adjacency`). Cada chave é o
id de uma tarefa; o valor é a lista de tarefas que **dependem dela** (as arestas que
**saem**: `blocker → blocked`). O método `Graph.from_database` monta essa estrutura lendo
o banco — cada `Dependency` vira um `adjacency[blocker] << blocked`.

**Por que lista e não matriz?** Porque a rede de tarefas é **esparsa**: cada tarefa
depende de poucas outras, não de quase todas. Para grafos esparsos, a lista gasta memória
proporcional ao **número de arestas reais** (não a N²) e é mais rápida para **percorrer os
vizinhos** de um vértice — que é o que os algoritmos aqui fazem o tempo todo.

> **Regra de bolso:** grafo **denso** + muitas perguntas do tipo "existe aresta X-Y?" →
> matriz. Grafo **esparso** + percorrer vizinhos → lista. Tarefas são o segundo caso.

---

## 4. Grau de entrada (in-degree) — o número-chave

O **grau de entrada** de um vértice é **quantas arestas chegam nele**. No nosso domínio:
**quantos pré-requisitos uma tarefa tem**.

No exemplo: a tarefa 1 tem grau de entrada 0 (ninguém aponta para ela → não depende de
nada); a tarefa 4 tem grau 2 (chegam `2→4` e `3→4`).

No código: `Graph#in_degrees` (`app/models/graph.rb`) calcula isso para todos os vértices.
Esse número é o **gatilho** do algoritmo principal: **grau de entrada 0 = tarefa liberada
para começar**.

---

## 5. BFS — busca em largura

**BFS** = *Breadth-First Search*, **busca em largura**. É um algoritmo para **percorrer um
grafo** a partir de um vértice de origem. A lógica em uma frase: *explore em ondas — visite
tudo a 1 passo de distância, depois tudo a 2 passos, depois a 3...*, em vez de mergulhar
fundo num caminho só (isso seria **DFS**, busca em **profundidade**).

### As duas ferramentas do BFS

O BFS precisa de exatamente **duas estruturas de apoio**, e entender o papel de cada uma é
entender o algoritmo:

- **Uma fila (FIFO — *first in, first out*)**: como fila de banco, quem entra primeiro sai
  primeiro. É ela que **garante a ordem por camadas** — como os vizinhos descobertos são
  sempre enfileirados no **fim**, eles só serão processados depois de todos os que já
  estavam na fila. Resultado: tudo a distância 1 sai antes de tudo a distância 2.
- **Um conjunto de "visitados"**: marca quem já foi descoberto. Sem ele, em um grafo com
  vários caminhos para o mesmo vértice (ou com ciclos), o algoritmo visitaria o mesmo nó
  várias vezes — e **nunca terminaria** num ciclo. É o que garante que **cada vértice entra
  na fila no máximo uma vez**.

### O algoritmo, passo a passo

1. Coloque o ponto de partida na fila e **marque-o como visto**.
2. Enquanto a fila não estiver vazia:
   1. **Tire o da frente** (`shift`) e processe-o.
   2. Olhe seus **vizinhos**. Para cada um **ainda não visto**: marque como visto e
      **enfileire no fim** (`push`).
3. Quando a fila esvazia, todos os vértices **alcançáveis** a partir da origem já foram
   visitados.

Como os vizinhos só são processados depois de todos que entraram antes deles, a exploração
sai naturalmente **em camadas de distância** (largura), não fundo a fundo (profundidade).

### Por que marcar *antes* de enfileirar?

Repare no passo 2.2: marcamos como visto **no momento de enfileirar**, não na hora de
processar. Isso evita que o mesmo vértice seja enfileirado duas vezes quando dois nós
diferentes apontam para ele. É um detalhe pequeno que muda a corretude.

### O código, lado a lado com o algoritmo

O BFS "puro" do projeto é `Graph#reachable?(from, to)` (`app/models/graph.rb:111`): ele
responde *"saindo de `from` e seguindo as setas, eu chego em `to`?"*. É o BFS clássico de
manual. Abaixo, **cada linha do código mapeada para o passo do algoritmo**:

```ruby
def reachable?(from, to)
  queue = [from]              # (1) coloca a ORIGEM na fila...
  seen  = { from => true }    # (1) ...e a marca como VISTA (o conjunto de visitados)

  until queue.empty?          # (2) repita enquanto houver o que explorar
    current = queue.shift     # (2.1) tira da FRENTE da fila — é o "first out" do FIFO

    return true if current == to   # achei o alvo: existe caminho from -> ... -> to

    dependents_of(current).each do |dependent|   # (2.2) olha os VIZINHOS de saída de `current`
      next if seen[dependent]                     #        já visto? ignora (não reenfileira)

      seen[dependent] = true                      #        marca ANTES de enfileirar
      queue.push(dependent)                       #        enfileira no FIM (vira camada seguinte)
    end
  end

  false                       # (3) a fila esvaziou sem achar `to`: NÃO é alcançável
end
```

| Parte do código                       | Papel no algoritmo BFS                                            |
| ------------------------------------- | ---------------------------------------------------------------- |
| `queue = [from]`                      | a **fila** FIFO, iniciada com o vértice de origem                |
| `seen = { from => true }`             | o **conjunto de visitados** (marca a origem de cara)             |
| `until queue.empty?`                  | o **laço principal**: roda até não sobrar nada a explorar        |
| `queue.shift`                         | **desenfileira pela frente** — garante a ordem por camadas       |
| `return true if current == to`        | **condição de parada com sucesso** (alvo encontrado)             |
| `dependents_of(current)`              | os **vizinhos** (arestas de saída) na lista de adjacência        |
| `next if seen[dependent]`             | **pula visitados** — impede laço infinito e trabalho repetido    |
| `seen[...] = true` antes de `push`    | **marca antes de enfileirar** (evita enfileirar duas vezes)      |
| `queue.push(dependent)`               | **enfileira pelo fim** — o que entra agora vira a próxima camada  |
| `false` no fim                        | esgotou os alcançáveis **sem** achar `to` → não alcançável       |

> **Custo:** cada vértice entra na fila no máximo uma vez e cada aresta é olhada no máximo
> uma vez, então o BFS roda em **O(V + E)** (vértices + arestas) — tempo linear no tamanho
> do grafo.

### Onde o BFS está no projeto

Há **dois usos** de BFS no código:

1. **BFS "puro"** — `Graph#reachable?(from, to)` — o código acima. Usado para **barrar
   ciclos** (seção 6).

2. **Kahn** — `Graph#levels` (`app/models/graph.rb`): a **ordenação topológica em ondas**,
   que é uma *variação de BFS* aplicada a um DAG. É o coração do projeto (seção 7).

---

## 6. Barrar ciclos com BFS de alcançabilidade

Antes de criar a aresta `blocker → blocked`, precisamos garantir que ela **não fecha um
ciclo**. Raciocínio: a aresta nova fecharia um ciclo **se e somente se** já existir um
caminho de volta, ou seja, se `blocked` já **alcança** `blocker` pelas setas existentes.

Por isso `DependenciesController#invalid?` (`app/controllers/dependencies_controller.rb`)
chama:

```ruby
Graph.from_database.reachable?(blocked.to_i, blocker.to_i)
```

Se `blocked` já chega em `blocker`, a dependência é recusada. O mesmo método também barra
**laços** (`blocker == blocked`) e **duplicatas**.

---

## 7. Kahn — ordenação topológica (o algoritmo principal)

A **ordenação topológica** é uma ordem dos vértices em que **toda tarefa aparece depois de
todos os seus pré-requisitos**. O **algoritmo de Kahn** a produz, em **ondas**, usando o
grau de entrada:

1. Comece pelas tarefas de **grau de entrada 0** (não dependem de nada) → **onda 0**.
2. "Conclua" essas tarefas: remova as setas que **saem** delas, o que **diminui o grau de
   entrada** dos vizinhos.
3. Quem chegar a **grau 0 agora** forma a **próxima onda**.
4. Repita até não sobrar ninguém.

Cada onda é um **nível**: as tarefas de um mesmo nível **podem ser feitas em paralelo**
(não dependem umas das outras). São as "ondas" mostradas no quadro.

Rodando o exemplo `1→{2,3}`, `2→4`, `3→4`, com `5` isolada:

| Onda | Tarefas liberadas | O que isso libera                         |
| ---- | ----------------- | ----------------------------------------- |
| 0    | `1, 5`            | concluir 1 baixa o grau de 2 e 3 para 0   |
| 1    | `2, 3`            | concluir 2 e 3 baixa o grau de 4 (2→1→0)  |
| 2    | `4`               | fim                                       |

Resultado de `levels`: `[[1, 5], [2, 3], [4]]`.

No código:
- `Graph#levels` — as ondas (lista de listas de ids).
- `Graph#topological_order` — as ondas "achatadas" numa única ordem válida.

### Por que Kahn é "BFS para DAG"

Mesma ideia central: avançar **em ondas** a partir de uma **fronteira inicial**,
processando uma onda inteira antes da seguinte. A diferença é o critério de entrada na
próxima onda:

- **BFS puro**: um vértice entra quando é **visto pela primeira vez**.
- **Kahn**: um vértice entra quando o seu **grau de entrada zera** (todos os
  pré-requisitos foram satisfeitos).

### Detecção de ciclo de graça

Se houver um ciclo, ninguém nele jamais chega a grau 0 (sempre sobra uma seta apontando
para o grupo). Logo, essas tarefas **nunca entram em onda alguma** e ficam de fora do
resultado. É isso que `Graph#cyclic?` detecta: se a ordenação cobre **menos** vértices do
que o grafo tem, sobrou gente presa num ciclo (`Graph#cyclic_nodes` lista quem).

---

## 8. A regra que libera um card

"Liberar um card" = permitir que uma tarefa **saia de `todo`**. A condição é a mesma do
grau de entrada 0, só que considerando **o que já está concluído de fato** no quadro:

> Uma tarefa está **liberada** quando **todos os seus pré-requisitos já estão `done`**.

Isso aparece em três camadas que se reforçam:

1. **No modelo** — `Task#available?` (`app/models/task.rb`):
   ```ruby
   def available?
     prerequisites.all?(&:done?)
   end
   ```
2. **No grafo (Kahn "ao vivo")** — `Graph#available(done_ids)` (`app/models/graph.rb`):
   calcula a **fronteira** — todas as tarefas ainda não concluídas cujos pré-requisitos
   já estão todos concluídos. É o que o quadro usa para saber quais cards mostrar como
   liberados (`@available_ids` em `BoardController#show`).
3. **No controlador (regra de transição)** — `TasksController#advance`: só deixa uma
   tarefa `todo` virar `doing` **se `task.available?`**; caso contrário, exibe um aviso.
   O recuo (`#regress`) protege o mesmo invariante no sentido inverso: só reabre uma
   tarefa `done` se nenhuma dependente já tiver começado.

O botão **"Executar próxima onda"** (`BoardController#advance_wave`) é literalmente **um
passo do Kahn**: conclui de uma vez **toda a onda liberada** (`Graph#available(done_ids)`).

---

## 9. Fluxo de funcionamento — quem chama quem

Esta seção mapeia, de ponta a ponta, **cada ação do usuário** até o algoritmo, mostrando
onde cada peça é chamada. Todas as rotas estão em `config/routes.rb`; toda ação termina
com um `redirect_to root_path`, que re-renderiza o quadro (fluxo A) — é assim que a tela
sempre reflete o estado mais novo.

### Visão geral das camadas

```
Navegador (HTML + Turbo + Stimulus)
        │  request HTTP
        ▼
Controller (Rails)  ── orquestra, valida transições
        │  usa
        ▼
Modelos AR (Task, Dependency)  +  Graph (PORO)  ── regras e algoritmo
        │  lê/grava
        ▼
Banco (SQLite)
```

O algoritmo (`Graph`) **nunca** roda no navegador. O Stimulus só dispara cliques em
intervalos (o "play"). Tudo de grafo acontece no servidor, em Ruby.

### A) Carregar o quadro — `GET /`

```
GET /  ──▶  BoardController#show            (board_controller.rb:4)
            │
            ├─ Task.order(:id).includes(...)            → carrega os vértices
            ├─ Graph.from_database                      (graph.rb:26) → monta a lista de adjacência
            │     └─ lê Task.pluck(:id) e Dependency.pluck(...)
            ├─ graph.levels        (graph.rb:69)  → @levels      (ondas de Kahn)
            ├─ graph.cyclic?       (graph.rb:97)  → @cyclic
            ├─ graph.cyclic_nodes  (graph.rb:102) → @cyclic_ids
            └─ graph.available(done_ids)  (graph.rb:135) → @available_ids   (fronteira liberada)
            │
            ▼
       views/board/show.html.erb
            └─ render "task" por tarefa, passando available: @available_ids.include?(task.id)
                 └─ _task.html.erb: se todo && !available → "🔒 bloqueada"; senão → "Iniciar ▶"
```

### B) Mover um card (Iniciar / Concluir) — `PATCH /tasks/:id/advance`

```
clique "Iniciar ▶" ou "Concluir ✓"   (_task.html.erb:26 / :32)
        │  button_to → PATCH advance_task_path(task)   (rota: routes.rb:9)
        ▼
TasksController#advance                 (tasks_controller.rb:16)
        ├─ task.todo?  → task.available?       (task.rb:27 → prerequisites.all?(&:done?))
        │      ├─ true  → task.doing!          (libera o card)
        │      └─ false → flash[:alert]        (BLOQUEIA no servidor, mesmo sem o 🔒 da tela)
        └─ task.doing? → task.done!
        ▼
   redirect_to root_path  → volta ao fluxo A (recalcula tudo)
```

Recuar é simétrico: **"◀ Reabrir"** → `PATCH .../regress` → `TasksController#regress`
(`tasks_controller.rb:35`), que só reabre uma tarefa `done` se `task.dependents.all?(&:todo?)`.

### C) Executar a próxima onda (1 passo do Kahn) — `POST /board/advance_wave`

```
clique "▶ Executar próxima onda"   (show.html.erb:57, form data-board-target="stepForm")
        │  POST board_advance_wave_path        (rota: routes.rb:16)
        ▼
BoardController#advance_wave            (board_controller.rb:19)
        ├─ Graph.from_database.available(done_ids)   → ids da onda liberada
        └─ Task.where(id: ids).update_all(status: "done")   → conclui a onda inteira
        ▼
   redirect_to root_path  → fluxo A
```

### D) Play automático (animação) — Stimulus

O "play" **não tem lógica de grafo**; ele só re-dispara o fluxo C em intervalos.

```
clique "▶ Play"  → board#togglePlay → play()       (board_controller.js:30)
        ├─ sessionStorage["board-playing"] = "1"    (sobrevive ao reload do Turbo)
        └─ scheduleStep()                           (board_controller.js:43)
              ├─ se availableValue <= 0 → pause()    (acabaram as ondas)
              └─ senão → setTimeout(stepForm.requestSubmit(), velocidade)
                          └─ submete o form do fluxo C  ──▶ recarrega a página

a cada reload:  board#connect (board_controller.js:15)
        └─ se ainda "playing" → scheduleStep() de novo  → loop até available == 0
```

O valor `availableValue` vem do servidor a cada render (`data-board-available-value="<%= @available_ids.size %>"`, `show.html.erb:56`) — ou seja, **o front pergunta ao Kahn quantas
tarefas sobraram** a cada onda.

### E) Criar dependência (aresta) — `POST /dependencies`  ← onde o BFS entra

```
form "🔗 Nova dependência"  (show.html.erb:114)  → POST dependencies_path  (routes.rb:13)
        ▼
DependenciesController#create          (dependencies_controller.rb:7)
        └─ invalid?(blocker, blocked)  (dependencies_controller.rb:27)
              ├─ laço?  (blocker == blocked)                → inválido
              ├─ exists?  (duplicata)                        → inválido
              └─ Graph.from_database.reachable?(blocked, blocker)   (graph.rb:111, BFS)
                       └─ se blocked já alcança blocker → criaria CICLO → inválido
        ├─ válido  → Dependency.create(...)   (nova aresta no grafo)
        └─ inválido → flash[:alert]
        ▼
   redirect_to root_path  → fluxo A
```

### F) Outras edições do grafo

| Ação                       | Rota                   | Chama                                    | Efeito no grafo            |
| -------------------------- | ---------------------- | ---------------------------------------- | -------------------------- |
| Criar tarefa               | `POST /tasks`          | `TasksController#create` (`:3`)          | adiciona **vértice**       |
| Remover tarefa             | `DELETE /tasks/:id`    | `TasksController#destroy` (`:9`)         | remove vértice **e** arestas (`dependent: :destroy` em `task.rb:11-15`) |
| Reiniciar quadro           | `POST /board/reset`    | `BoardController#reset` (`:26`)          | tudo volta a `todo`        |

---

## 10. Mapa rápido: conceito → arquivo

| Conceito                                   | Onde está no código                                        |
| ------------------------------------------ | ---------------------------------------------------------- |
| Vértice / aresta                           | `app/models/task.rb` · `app/models/dependency.rb`          |
| Dígrafo (aresta direcionada `blocker→blocked`) | `app/models/dependency.rb`                             |
| Lista de adjacência                        | `app/models/graph.rb` (`@adjacency`, `from_database`)      |
| Grau de entrada (in-degree)                | `Graph#in_degrees`                                         |
| **BFS puro** (alcançabilidade)             | `Graph#reachable?`                                         |
| Barrar ciclo na criação de aresta          | `DependenciesController#invalid?`                          |
| **Kahn / ordenação topológica em ondas**   | `Graph#levels` (coração) · `Graph#topological_order`       |
| Detecção de ciclo                          | `Graph#cyclic?` · `Graph#cyclic_nodes`                     |
| Liberar um card (fronteira)                | `Graph#available` · `Task#available?` · `TasksController#advance` |
| Um passo do Kahn no quadro                 | `BoardController#advance_wave`                             |

Os testes em `test/models/graph_test.rb` exercitam cada peça isolada com números
pequenos — são um ótimo complemento de leitura.

---

*Documento produzido com apoio de IA e sujeito a revisão humana.*
