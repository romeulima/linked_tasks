class DependenciesController < ApplicationController
  # Cria uma ARESTA DIRECIONADA blocker -> blocked, barrando três casos:
  #   - laço (blocker == blocked)
  #   - duplicata (a mesma dependência já existe)
  #   - CICLO: se "blocked" já alcança "blocker" pelo grafo, a nova aresta
  #     fecharia um ciclo e tornaria a ordenação topológica impossível.
  def create
    blocker = params[:blocker_id]
    blocked = params[:blocked_id]

    if invalid?(blocker, blocked)
      flash[:alert] = "Dependência inválida (laço, duplicada ou criaria um ciclo)."
    else
      Dependency.create(blocker_id: blocker, blocked_id: blocked)
    end

    redirect_to root_path
  end

  def destroy
    Dependency.find(params[:id]).destroy
    redirect_to root_path
  end

  private

  def invalid?(blocker, blocked)
    return true if blocker.blank? || blocked.blank? || blocker == blocked
    return true if exists?(blocker, blocked)

    # blocked -> ... -> blocker já existe? Então blocker -> blocked fecharia um ciclo.
    Graph.from_database.reachable?(blocked.to_i, blocker.to_i)
  end

  def exists?(blocker, blocked)
    Dependency.where(blocker_id: blocker, blocked_id: blocked).exists?
  end
end
