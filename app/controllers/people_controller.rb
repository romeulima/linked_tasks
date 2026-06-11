class PeopleController < ApplicationController
  # Cria um novo VÉRTICE. x / y vêm do ponto onde o usuário clicou no SVG.
  def create
    Person.create(
      name: params[:name].presence || "Sem nome",
      x: params[:x].presence || 480,
      y: params[:y].presence || 310
    )
    redirect_to root_path
  end

  # Remove o vértice (e, por dependent: :destroy, todas as suas arestas).
  def destroy
    Person.find(params[:id]).destroy
    redirect_to root_path
  end
end
