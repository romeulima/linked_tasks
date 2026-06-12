# Task é um VÉRTICE do grafo. status: todo -> doing -> done (fluxo do Kanban).
class Task < ApplicationRecord
  enum :status, { todo: "todo", doing: "doing", done: "done" }

  has_many :as_blocker, class_name: "Dependency",
                        foreign_key: :blocker_id, dependent: :destroy
  has_many :as_blocked, class_name: "Dependency",
                        foreign_key: :blocked_id, dependent: :destroy

  # Pré-requisitos: precisam terminar antes desta começar.
  has_many :prerequisites, through: :as_blocked, source: :blocker
  # Dependentes: só podem começar depois desta.
  has_many :dependents, through: :as_blocker, source: :blocked

  validates :name, presence: true

  # Liberada quando todos os pré-requisitos já foram concluídos.
  def available?
    prerequisites.all?(&:done?)
  end
end
