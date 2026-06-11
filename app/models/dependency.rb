# Dependency é uma ARESTA DIRECIONADA do grafo: blocker -> blocked.
#
# Significa: "blocker precisa estar concluída antes de blocked poder começar".
# A direção importa — é ela que a ordenação topológica respeita.
class Dependency < ApplicationRecord
  belongs_to :blocker, class_name: "Task"
  belongs_to :blocked, class_name: "Task"
end
