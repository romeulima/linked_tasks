require "test_helper"

class GraphTest < ActiveSupport::TestCase
  # Grafo montado à mão (sem banco) para testar o algoritmo de forma isolada:
  #
  #   1 - 2 - 4
  #   |       |
  #   3 ------+        5 (isolado, sem conexões)
  #
  def build_graph
    Graph.new(
      1 => [2, 3],
      2 => [1, 4],
      3 => [1, 4],
      4 => [2, 3],
      5 => []
    )
  end

  test "bfs atribui distância 0 à origem" do
    assert_equal 0, build_graph.bfs(1)[1]
  end

  test "bfs calcula a menor distância em número de arestas" do
    distances = build_graph.bfs(1)
    assert_equal 1, distances[2]
    assert_equal 1, distances[3]
    assert_equal 2, distances[4] # caminho mais curto tem 2 saltos
  end

  test "bfs não alcança nós de outro componente" do
    refute build_graph.bfs(1).key?(5)
  end

  test "waves agrupa os nós por onda, em ordem" do
    assert_equal [[1], [2, 3], [4]], build_graph.waves(1)
  end
end
