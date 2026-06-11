# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Projeto

Desafio acadêmico de **grafos**. Cenário: **propagação em rede** — um boato se espalha por
uma rede de contatos e a app mostra, em ondas, quem fica sabendo a cada passo (algoritmo **BFS**).

- **Vértice** = pessoa (`Person`) · **Aresta** = conexão (`Connection`, não-direcionada)
- **Estrutura**: lista de adjacência · **Algoritmo**: BFS (distância = onda em que soube)

## Stack

Ruby on Rails 8.1 · importmap + Turbo + Stimulus (sem framework JS / sem Node) · Tailwind · SQLite.

## Comandos

```bash
bin/dev          # sobe o app (use este, não 'rails server' — recompila o Tailwind)
bin/rails db:seed   # (re)popula a rede de exemplo (apaga e recria os dados)
bin/rails test      # testes
```

## Arquitetura

**O algoritmo vive em Ruby (servidor); o Stimulus só anima/edita — nunca roda o BFS.**

- `app/models/graph.rb` — **núcleo**: PORO (não-ActiveRecord) com a lista de adjacência e
  `#bfs` / `#waves`. Testado isolado em `test/models/graph_test.rb`.
- `app/models/{person,connection}.rb` — persistência. `Person` tem `x`/`y` (posição no SVG).
  Rede de exemplo em `db/seeds.rb`.
- `SimulationsController#show` (root) + `infection_controller.js` — roda o BFS no servidor,
  injeta `data-distance` nos nós; o Stimulus revela as ondas (passo a passo / play automático).
- `People`/`ConnectionsController` + `editor_controller.js` — edição do grafo por cliques no
  SVG (add/connect/remove via forms Turbo). `ConnectionsController` barra laços e duplicatas.

## Referência

Resumo de DFS/BFS/Dijkstra em [`algoritmos-de-grafos.md`](algoritmos-de-grafos.md).
