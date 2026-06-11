# Graph — representação do grafo DIRECIONADO via LISTA DE ADJACÊNCIA e o
# algoritmo de ORDENAÇÃO TOPOLÓGICA (Kahn).
#
# Esta é a peça central do desafio. Ela NÃO é um modelo do ActiveRecord:
# é um objeto Ruby puro (PORO) que carrega a topologia das tarefas em memória
# e executa o algoritmo sobre ela.
#
# Estrutura escolhida: LISTA DE ADJACÊNCIA.
#   adjacency = { 1 => [2, 3], 2 => [4], ... }
#   Cada chave é um vértice (id da tarefa); o valor é a lista de tarefas que
#   DEPENDEM dela (as arestas que SAEM: blocker -> blocked).
#   A rede de tarefas é esparsa, então a lista gasta bem menos memória que uma
#   matriz N x N.
#
# Algoritmo: KAHN (uma variação de BFS). Ele produz uma ORDENAÇÃO TOPOLÓGICA:
# uma ordem em que toda tarefa aparece depois de todos os seus pré-requisitos.
# A ideia, em ondas:
#   1. Comece pelas tarefas SEM pré-requisitos (grau de entrada 0).
#   2. "Conclua" essas tarefas; isso libera as que dependiam delas.
#   3. Repita com as recém-liberadas, até não sobrar ninguém.
# Cada onda é um "nível" que pode rodar em paralelo — as colunas da animação.
class Graph
  attr_reader :adjacency

  # Monta a lista de adjacência a partir das tarefas e dependências do banco.
  def self.from_database
    adjacency = Hash.new { |hash, key| hash[key] = [] }

    # Garante que tarefas sem nenhuma dependência também existam no grafo.
    Task.pluck(:id).each { |id| adjacency[id] }

    Dependency.pluck(:blocker_id, :blocked_id).each do |blocker, blocked|
      adjacency[blocker] << blocked # aresta DIRECIONADA: blocker -> blocked
    end

    new(adjacency)
  end

  def initialize(adjacency)
    @adjacency = adjacency
  end

  def nodes
    @adjacency.keys
  end

  # Tarefas que dependem diretamente de `id` (vizinhos de saída).
  def dependents_of(id)
    @adjacency[id] || []
  end

  # Grau de entrada de cada vértice = quantos pré-requisitos ele tem.
  def in_degrees
    degree = Hash.new(0)
    nodes.each { |id| degree[id] += 0 } # garante 0 para quem não recebe arestas
    @adjacency.each_value do |dependents|
      dependents.each { |id| degree[id] += 1 }
    end
    degree
  end

  # Ordenação topológica em NÍVEIS (as ondas do algoritmo de Kahn).
  #
  #   levels => [[ids sem pré-requisito], [ids liberados em seguida], ...]
  #
  # Cada índice é um "passo": tarefas no mesmo nível podem ser feitas em paralelo.
  # Se houver um CICLO, as tarefas presas no ciclo NÃO aparecem em nível nenhum
  # (é impossível ordená-las) — use #cyclic? para detectar essa situação.
  def levels
    degree = in_degrees
    current = nodes.select { |id| degree[id].zero? }.sort

    result = []
    until current.empty?
      result << current

      following = []
      current.each do |id|
        dependents_of(id).each do |dependent|
          degree[dependent] -= 1 # "conclui" id: remove a aresta que liberava o dependente
          following << dependent if degree[dependent].zero?
        end
      end
      current = following.sort
    end

    result
  end

  # A ordenação topológica achatada numa única lista (ordem de execução válida).
  def topological_order
    levels.flatten
  end

  # Há ciclo? Se a ordenação não conseguiu incluir TODOS os vértices, então
  # sobrou um grupo com dependências circulares (impossível de ordenar).
  def cyclic?
    topological_order.size < nodes.size
  end

  # Vértices que ficaram de fora da ordenação (presos em um ciclo).
  def cyclic_nodes
    nodes - topological_order
  end

  # `to` é alcançável a partir de `from` seguindo as arestas? (BFS)
  #
  # Usado para IMPEDIR CICLOS: antes de criar a aresta blocker -> blocked,
  # verificamos se já existe um caminho blocked -> ... -> blocker. Se existir,
  # a nova aresta fecharia um ciclo.
  def reachable?(from, to)
    queue = [from]
    seen = { from => true }

    until queue.empty?
      current = queue.shift
      return true if current == to

      dependents_of(current).each do |dependent|
        next if seen[dependent]

        seen[dependent] = true
        queue.push(dependent)
      end
    end

    false
  end

  # A FRONTEIRA do Kahn no estado atual do quadro: tarefas que AINDA não foram
  # concluídas mas cujos pré-requisitos JÁ estão todos concluídos — ou seja,
  # as tarefas liberadas para começar agora.
  #
  #   available(done_ids) => [ids liberados]
  def available(done_ids)
    done = done_ids.to_set
    prerequisites = build_prerequisites

    nodes.reject { |id| done.include?(id) }
         .select { |id| prerequisites[id].all? { |pre| done.include?(pre) } }
         .sort
  end

  private

  # Mapa inverso: para cada tarefa, a lista de pré-requisitos (arestas que CHEGAM).
  def build_prerequisites
    prerequisites = Hash.new { |hash, key| hash[key] = [] }
    nodes.each { |id| prerequisites[id] }
    @adjacency.each do |blocker, dependents|
      dependents.each { |dependent| prerequisites[dependent] << blocker }
    end
    prerequisites
  end
end
