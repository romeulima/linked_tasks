class BoardController < ApplicationController
  # Quadro Kanban. Roda a ordenação topológica (Kahn) sobre o grafo de tarefas
  # e prepara tudo o que a view precisa para mostrar as colunas e os níveis.
  def show
    @tasks = Task.order(:id).includes(:prerequisites, :dependents).to_a
    graph = Graph.from_database

    @levels = graph.levels                 # ondas da ordenação topológica
    @cyclic = graph.cyclic?                 # há dependência circular?
    @cyclic_ids = graph.cyclic_nodes        # tarefas presas no ciclo
    @available_ids = graph.available(done_ids) # fronteira liberada agora (Kahn ao vivo)

    @by_status = @tasks.group_by(&:status)
    @done_count = @tasks.count(&:done?)
  end

  # Um passo do Kahn no quadro: conclui TODA a onda atualmente liberada.
  # (As tarefas liberadas "ao mesmo tempo" formam um nível do algoritmo.)
  def advance_wave
    ids = Graph.from_database.available(done_ids)
    Task.where(id: ids).update_all(status: "done", updated_at: Time.current)
    redirect_to root_path
  end

  # Reinicia o quadro: todas as tarefas voltam para "todo".
  def reset
    Task.update_all(status: "todo", updated_at: Time.current)
    redirect_to root_path
  end

  private

  def done_ids
    Task.where(status: "done").pluck(:id)
  end
end
