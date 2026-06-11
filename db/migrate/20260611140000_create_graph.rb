class CreateGraph < ActiveRecord::Migration[8.1]
  def change
    # Vértices do grafo: cada TAREFA do projeto.
    # status segue o fluxo do Kanban: todo -> doing -> done.
    create_table :tasks do |t|
      t.string :name, null: false
      t.string :status, null: false, default: "todo"

      t.timestamps
    end

    # Arestas do grafo: uma DEPENDÊNCIA entre duas tarefas.
    # A aresta é DIRECIONADA: blocker -> blocked
    #   "blocker precisa estar concluída antes de blocked poder começar".
    # É essa direção que a ordenação topológica (Kahn) respeita.
    create_table :dependencies do |t|
      t.references :blocker, null: false, foreign_key: { to_table: :tasks }
      t.references :blocked, null: false, foreign_key: { to_table: :tasks }

      t.timestamps
    end

    # Evita a mesma dependência duplicada na mesma direção.
    add_index :dependencies, [:blocker_id, :blocked_id], unique: true
  end
end
