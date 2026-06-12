class BoardController < ApplicationController
  # Roda Kahn sobre o grafo e prepara os dados do Kanban.
  def show
    @tasks = Task.order(:id).includes(:prerequisites, :dependents).to_a
    graph = Graph.from_database

    @levels = graph.levels
    @cyclic = graph.cyclic?
    @cyclic_ids = graph.cyclic_nodes
    @available_ids = graph.available(done_ids)

    @by_status = @tasks.group_by(&:status)
    @done_count = @tasks.count(&:done?)
  end

  # Um passo do Kahn: conclui toda a onda atualmente liberada.
  def advance_wave
    ids = Graph.from_database.available(done_ids)
    Task.where(id: ids).update_all(status: "done", updated_at: Time.current)
    redirect_to root_path
  end

  def reset
    Task.update_all(status: "todo", updated_at: Time.current)
    redirect_to root_path
  end

  private

  def done_ids
    Task.where(status: "done").pluck(:id)
  end
end
