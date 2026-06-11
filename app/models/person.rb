# Person é um VÉRTICE do grafo (um nó da rede de contatos).
class Person < ApplicationRecord
  # Uma pessoa pode aparecer em qualquer uma das duas pontas de uma conexão.
  has_many :connections_as_a, class_name: "Connection",
                              foreign_key: :person_a_id, dependent: :destroy
  has_many :connections_as_b, class_name: "Connection",
                              foreign_key: :person_b_id, dependent: :destroy

  validates :name, presence: true

  # IDs dos vizinhos diretos (arestas não-direcionadas): junta as duas pontas.
  def neighbor_ids
    ids_a = Connection.where(person_a_id: id).pluck(:person_b_id)
    ids_b = Connection.where(person_b_id: id).pluck(:person_a_id)
    (ids_a + ids_b).uniq
  end

  def neighbors
    Person.where(id: neighbor_ids)
  end
end
