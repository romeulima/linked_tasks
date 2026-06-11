# Graph — representação do grafo via LISTA DE ADJACÊNCIA e o algoritmo BFS.
#
# Esta é a peça central do desafio. Ela NÃO é um modelo do ActiveRecord:
# é um objeto Ruby puro (PORO) que carrega a topologia da rede em memória e
# executa o algoritmo sobre ela.
#
# Estrutura escolhida: LISTA DE ADJACÊNCIA.
#   adjacency = { 1 => [2, 3], 2 => [1], 3 => [1], ... }
#   Cada chave é um vértice (id da pessoa); o valor é a lista de vizinhos.
#   Vantagem para este caso: a rede é ESPARSA (cada pessoa tem poucos contatos),
#   então a lista gasta bem menos memória que uma matriz N x N.
#
# Algoritmo: BFS (Busca em Largura). Ele explora a rede em "ondas" a partir de
# uma origem — exatamente o comportamento de um boato/contágio se espalhando:
# primeiro os contatos diretos, depois os contatos dos contatos, e assim por diante.
class Graph
  attr_reader :adjacency

  # Monta a lista de adjacência a partir das pessoas e conexões do banco.
  def self.from_database
    adjacency = Hash.new { |hash, key| hash[key] = [] }

    # Garante que pessoas sem nenhuma conexão também existam no grafo (nós isolados).
    Person.pluck(:id).each { |id| adjacency[id] }

    Connection.pluck(:person_a_id, :person_b_id).each do |a, b|
      adjacency[a] << b
      adjacency[b] << a # não-direcionado: a aresta vale nos dois sentidos
    end

    new(adjacency)
  end

  def initialize(adjacency)
    @adjacency = adjacency
  end

  def neighbors(id)
    @adjacency[id] || []
  end

  # BFS a partir de `source`.
  #
  # Retorna um Hash { id_da_pessoa => distância em ondas até a origem }.
  #   - A origem tem distância 0.
  #   - Os contatos diretos têm distância 1.
  #   - Pessoas em outro componente (inalcançáveis) NÃO aparecem no resultado.
  def bfs(source)
    distance = { source => 0 }
    queue = [source] # FILA (FIFO) — é o que faz o BFS explorar em ondas

    until queue.empty?
      current = queue.shift # remove da FRENTE da fila

      neighbors(current).each do |neighbor|
        next if distance.key?(neighbor) # já visitado: ignora

        distance[neighbor] = distance[current] + 1
        queue.push(neighbor) # entra no FIM da fila
      end
    end

    distance
  end

  # Agrupa o resultado do BFS em ondas:
  #   waves(source) => [[ids da onda 0], [ids da onda 1], ...]
  # Cada índice do array é um "passo" da animação na interface.
  def waves(source)
    bfs(source)
      .group_by { |_id, dist| dist }
      .sort_by { |dist, _pairs| dist }
      .map { |_dist, pairs| pairs.map(&:first) }
  end
end
