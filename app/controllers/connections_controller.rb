class ConnectionsController < ApplicationController
  # Cria uma ARESTA entre duas pessoas, evitando laços e duplicatas
  # (a aresta é não-direcionada, então A-B e B-A são a mesma coisa).
  def create
    a = params[:person_a_id]
    b = params[:person_b_id]

    if a.present? && b.present? && a != b && !connection_exists?(a, b)
      Connection.create(person_a_id: a, person_b_id: b)
    end

    redirect_to root_path
  end

  def destroy
    Connection.find(params[:id]).destroy
    redirect_to root_path
  end

  private

  def connection_exists?(a, b)
    Connection.where(person_a_id: a, person_b_id: b)
              .or(Connection.where(person_a_id: b, person_b_id: a))
              .exists?
  end
end
