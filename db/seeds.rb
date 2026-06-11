# Projeto de exemplo: lançar um site. As dependências formam um DAG (grafo
# direcionado acíclico) com vários níveis, para a ordenação topológica (Kahn)
# render ondas bem visíveis no quadro.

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

# blocker  =>  precisa vir antes de  =>  blocked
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
