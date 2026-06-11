require "test_helper"

class GraphTest < ActiveSupport::TestCase
  # DAG montado à mão (sem banco). Arestas DIRECIONADAS blocker -> blocked:
  #
  #   1 -> 2 -> 4
  #   1 -> 3 -> 4        5 (isolada, sem dependências)
  #
  # Ou seja: 1 antes de 2 e 3; 2 e 3 antes de 4.
  def build_graph
    Graph.new(
      1 => [2, 3],
      2 => [4],
      3 => [4],
      4 => [],
      5 => []
    )
  end

  test "in_degrees conta os pré-requisitos de cada vértice" do
    degrees = build_graph.in_degrees
    assert_equal 0, degrees[1]
    assert_equal 1, degrees[2]
    assert_equal 2, degrees[4] # depende de 2 e de 3
    assert_equal 0, degrees[5]
  end

  test "levels agrupa os vértices em ondas do Kahn" do
    # Nível 0: sem pré-requisito (1 e a isolada 5); nível 1: 2 e 3; nível 2: 4.
    assert_equal [[1, 5], [2, 3], [4]], build_graph.levels
  end

  test "topological_order respeita as dependências" do
    order = build_graph.topological_order
    assert order.index(1) < order.index(2), "1 deve vir antes de 2"
    assert order.index(2) < order.index(4), "2 deve vir antes de 4"
    assert order.index(3) < order.index(4), "3 deve vir antes de 4"
  end

  test "grafo sem ciclo não é cyclic?" do
    refute build_graph.cyclic?
  end

  test "detecta ciclo quando a ordenação não cobre todos os vértices" do
    cyclic = Graph.new(1 => [2], 2 => [3], 3 => [1])
    assert cyclic.cyclic?
    assert_equal [1, 2, 3], cyclic.cyclic_nodes.sort
  end

  test "reachable? segue as arestas direcionadas" do
    graph = build_graph
    assert graph.reachable?(1, 4)      # 1 -> 2 -> 4
    refute graph.reachable?(4, 1)      # não há volta (é direcionado)
    refute graph.reachable?(1, 5)      # 5 é isolada
  end

  test "available retorna a fronteira liberada dado o que já está concluído" do
    graph = build_graph
    # Nada concluído: só quem não tem pré-requisito (1 e 5).
    assert_equal [1, 5], graph.available([])
    # Concluído 1: libera 2 e 3 (5 já não conta, segue liberada também).
    assert_equal [2, 3, 5], graph.available([1])
    # Concluídos 1, 2, 3: libera 4.
    assert_equal [4, 5], graph.available([1, 2, 3])
  end
end
