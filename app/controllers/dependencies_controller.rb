class DependenciesController < ApplicationController
  # Cria a aresta blocker -> blocked, barrando laço, duplicata e ciclo.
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

    # Se blocked já alcança blocker, a nova aresta fecharia um ciclo.
    Graph.from_database.reachable?(blocked.to_i, blocker.to_i)
  end

  def exists?(blocker, blocked)
    Dependency.where(blocker_id: blocker, blocked_id: blocked).exists?
  end
end
