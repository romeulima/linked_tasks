# Mini Resumo — Algoritmos de Grafos

## DFS (Busca em Profundidade / Depth-First Search)

- Vai fundo num caminho até o fim, depois volta e tenta outro (**backtracking**)
- Estrutura: **pilha** (ou recursão)
- Usos: detectar ciclos, ordenação topológica, componentes conexos, labirintos
- ⚠️ Não garante caminho mínimo
- Complexidade: `O(V + E)`

## BFS (Busca em Largura / Breadth-First Search)

- Explora em camadas: vizinhos primeiro, depois vizinhos dos vizinhos
- Estrutura: **fila (FIFO)**
- Usos: menor caminho em **número de arestas** (grafos sem peso)
- Complexidade: `O(V + E)`

## Dijkstra

- BFS generalizado: sempre expande o vértice de menor distância acumulada (algoritmo **guloso**)
- Estrutura: **fila de prioridade (min-heap)**
- Usos: menor caminho em **custo total** (pesos ≥ 0), de uma origem para todos os destinos (*single-source shortest path*)
- Saída: `dist[]` (distâncias mínimas) + `prev[]` (predecessores, para reconstruir os caminhos)
- ⚠️ Não funciona com pesos negativos (nesse caso, use **Bellman-Ford**)
- Complexidade: `O((V + E) log V)`

## Tabela comparativa

| Algoritmo | Estrutura de dados | Encontra |
|-----------|-------------------|----------|
| DFS | Pilha | "Existe caminho? Tem ciclo?" — exploração profunda |
| BFS | Fila | Menor caminho em **arestas** (grafo sem peso) |
| Dijkstra | Fila de prioridade | Menor caminho em **custo** (pesos ≥ 0) |

## Em uma frase cada

- **DFS** → *"Explora tudo, indo fundo"*
- **BFS** → *"Explora tudo, em ondas — e acha o caminho mais curto sem pesos"*
- **Dijkstra** → *"Acha o caminho mais barato com pesos"*

## Observações

- A progressão **pilha → fila → fila de prioridade** muda completamente o comportamento do algoritmo.
- Em games: BFS/Dijkstra/A* são a base de *pathfinding*; DFS aparece em geração procedural de labirintos.
