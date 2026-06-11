# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Projeto

Desafio acadêmico de **grafos**. Cenário: **gerenciador de tarefas com dependências** —
um quadro Kanban onde as tarefas só podem começar depois dos seus pré-requisitos. A app
mostra, em ondas, a ordem válida de execução (**ordenação topológica**, algoritmo de **Kahn**,
uma variação de BFS).

- **Vértice** = tarefa (`Task`, com `status`: todo/doing/done) · **Aresta** = dependência
  (`Dependency`, **direcionada**: `blocker → blocked`)
- **Estrutura**: lista de adjacência · **Algoritmo**: ordenação topológica de Kahn
  (níveis = ondas que podem rodar em paralelo). Também usa BFS de alcançabilidade para
  **barrar ciclos** ao criar dependências.

## Stack

Ruby on Rails 8.1 · importmap + Turbo + Stimulus (sem framework JS / sem Node) · Tailwind · SQLite.

## Comandos

```bash
bin/dev          # sobe o app (use este, não 'rails server' — recompila o Tailwind)
bin/rails db:seed   # (re)popula o projeto de exemplo (apaga e recria os dados)
bin/rails test      # testes
```

## Arquitetura

**O algoritmo vive em Ruby (servidor); o Stimulus só anima — nunca roda o Kahn.**

- `app/models/graph.rb` — **núcleo**: PORO (não-ActiveRecord) com a lista de adjacência
  direcionada e `#levels`/`#topological_order`/`#cyclic?` (Kahn), `#reachable?` (BFS, p/ ciclos)
  e `#available` (a fronteira de grau-de-entrada 0 — o Kahn "ao vivo"). Testado isolado em
  `test/models/graph_test.rb`.
- `app/models/{task,dependency}.rb` — persistência. `Task#available?` checa se os pré-requisitos
  já foram concluídos. Projeto de exemplo em `db/seeds.rb`.
- `BoardController#show` (root) — roda Kahn no servidor e monta o Kanban. `#advance_wave` conclui
  uma onda inteira (1 passo do Kahn); `#reset` zera. `board_controller.js` só faz o play automático
  (re-dispara `advance_wave` em intervalos, sobrevivendo aos reloads via sessionStorage).
- `TasksController` — `create`/`destroy` e `advance`/`regress` (transições de status que **validam o
  invariante do DAG** no servidor). `DependenciesController` cria arestas barrando laços, duplicatas
  e **ciclos** (via `Graph#reachable?`).

## Referência

Resumo de DFS/BFS/Dijkstra em [`algoritmos-de-grafos.md`](algoritmos-de-grafos.md).
