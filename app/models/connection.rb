# Connection é uma ARESTA do grafo: liga duas pessoas (amizade/contato).
# É não-direcionada — a ordem person_a / person_b não importa para a propagação.
class Connection < ApplicationRecord
  belongs_to :person_a, class_name: "Person"
  belongs_to :person_b, class_name: "Person"
end
