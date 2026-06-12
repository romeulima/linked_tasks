# Dependency é uma ARESTA DIRECIONADA: blocker -> blocked
# ("blocker precisa terminar antes de blocked começar").
class Dependency < ApplicationRecord
  belongs_to :blocker, class_name: "Task"
  belongs_to :blocked, class_name: "Task"
end
