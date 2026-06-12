# Grafo DIRECIONADO em lista de adjacência + ordenação topológica de Kahn.
# PORO (não-ActiveRecord): carrega a topologia das tarefas em memória.
#
#   adjacency = { 1 => [2, 3], ... }  # chave = tarefa; valor = quem depende dela
#
# Kahn (variação de BFS) ordena em ondas: começa pelas tarefas sem pré-requisito
# (grau de entrada 0), "conclui" cada onda liberando as seguintes, e repete.
class Graph
  attr_reader :adjacency

  def self.from_database
    adjacency = Hash.new { |hash, key| hash[key] = [] }

    # Tarefas sem dependência também precisam existir no grafo.
    Task.pluck(:id).each { |id| adjacency[id] }

    Dependency.pluck(:blocker_id, :blocked_id).each do |blocker, blocked|
      adjacency[blocker] << blocked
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
    nodes.each { |id| degree[id] += 0 }
    @adjacency.each_value do |dependents|
      dependents.each { |id| degree[id] += 1 }
    end
    degree
  end

  # Ordenação topológica em NÍVEIS (ondas de Kahn): [[sem pré-req], [liberados em
  # seguida], ...]. Tarefas presas em ciclo não aparecem (ver #cyclic?).
  def levels
    degree = in_degrees
    current = nodes.select { |id| degree[id].zero? }.sort

    result = []
    until current.empty?
      result << current

      following = []
      current.each do |id|
        dependents_of(id).each do |dependent|
          degree[dependent] -= 1
          following << dependent if degree[dependent].zero?
        end
      end
      current = following.sort
    end

    result
  end

  def topological_order
    levels.flatten
  end

  # Sobrou vértice fora da ordenação => há um grupo circular.
  def cyclic?
    topological_order.size < nodes.size
  end

  def cyclic_nodes
    nodes - topological_order
  end

  # `to` é alcançável a partir de `from` (BFS). Barra ciclos: antes de criar
  # blocker -> blocked, checa se já existe caminho blocked -> ... -> blocker.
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

  # Fronteira do Kahn no estado atual: tarefas ainda não concluídas cujos
  # pré-requisitos já estão todos em `done_ids` — as liberadas para começar agora.
  def available(done_ids)
    done = done_ids.to_set
    prerequisites = build_prerequisites

    nodes.reject { |id| done.include?(id) }
         .select { |id| prerequisites[id].all? { |pre| done.include?(pre) } }
         .sort
  end

  private

  # Mapa inverso: para cada tarefa, seus pré-requisitos (arestas que chegam).
  def build_prerequisites
    prerequisites = Hash.new { |hash, key| hash[key] = [] }
    nodes.each { |id| prerequisites[id] }
    @adjacency.each do |blocker, dependents|
      dependents.each { |dependent| prerequisites[dependent] << blocker }
    end
    prerequisites
  end
end
