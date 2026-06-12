# Projeto de exemplo (lançar um site): um DAG com vários níveis para a
# ordenação topológica render ondas visíveis no quadro.

Dependency.delete_all
Task.delete_all

tasks = %w[
  Requisitos
  Modelar-banco
  Desenhar-UI
  Documentação
  Backend-API
  Frontend
  Testes
  Deploy
].index_with { |name| Task.create!(name: name.tr("-", " ")) }

# blocker => blocked (blocker vem antes)
deps = [
  ["Requisitos",    "Modelar-banco"],
  ["Requisitos",    "Desenhar-UI"],
  ["Requisitos",    "Documentação"],
  ["Modelar-banco", "Backend-API"],
  ["Backend-API",   "Frontend"],
  ["Desenhar-UI",   "Frontend"],
  ["Backend-API",   "Testes"],
  ["Frontend",      "Deploy"],
  ["Testes",        "Deploy"]
]

deps.each do |blocker, blocked|
  Dependency.create!(blocker: tasks.fetch(blocker), blocked: tasks.fetch(blocked))
end

puts "Criadas #{Task.count} tarefas e #{Dependency.count} dependências."
