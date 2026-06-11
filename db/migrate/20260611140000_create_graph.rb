class CreateGraph < ActiveRecord::Migration[8.1]
  def change
    # Vértices do grafo: cada pessoa da rede.
    # x / y são as coordenadas usadas para desenhar o nó no SVG da interface.
    create_table :people do |t|
      t.string :name, null: false
      t.integer :x, null: false, default: 0
      t.integer :y, null: false, default: 0

      t.timestamps
    end

    # Arestas do grafo: uma conexão (amizade) entre duas pessoas.
    # A aresta é NÃO-DIRECIONADA — vale para os dois lados.
    create_table :connections do |t|
      t.references :person_a, null: false, foreign_key: { to_table: :people }
      t.references :person_b, null: false, foreign_key: { to_table: :people }

      t.timestamps
    end

    # Evita a mesma aresta duplicada na mesma direção.
    add_index :connections, [:person_a_id, :person_b_id], unique: true
  end
end
