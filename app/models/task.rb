# Task é um VÉRTICE do grafo (uma tarefa do projeto).
#
# O status acompanha o fluxo do Kanban:
#   todo  -> ainda não começou
#   doing -> em andamento
#   done  -> concluída
class Task < ApplicationRecord
  enum :status, { todo: "todo", doing: "doing", done: "done" }

  # Arestas em que esta tarefa é a BLOQUEADORA (ela vem antes).
  has_many :as_blocker, class_name: "Dependency",
                        foreign_key: :blocker_id, dependent: :destroy
  # Arestas em que esta tarefa é a BLOQUEADA (ela vem depois).
  has_many :as_blocked, class_name: "Dependency",
                        foreign_key: :blocked_id, dependent: :destroy

  # Pré-requisitos: tarefas que precisam terminar antes desta começar.
  has_many :prerequisites, through: :as_blocked, source: :blocker
  # Dependentes: tarefas que só podem começar depois desta.
  has_many :dependents, through: :as_blocker, source: :blocked

  validates :name, presence: true

  # A tarefa está LIBERADA quando todos os pré-requisitos já foram concluídos.
  # (É exatamente a condição de "grau de entrada 0" do algoritmo de Kahn,
  #  considerando apenas as arestas ainda não satisfeitas.)
  def available?
    prerequisites.all?(&:done?)
  end
end
