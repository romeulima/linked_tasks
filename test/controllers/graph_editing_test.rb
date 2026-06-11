require "test_helper"

class GraphEditingTest < ActionDispatch::IntegrationTest
  test "cria uma tarefa" do
    assert_difference "Task.count", 1 do
      post tasks_path, params: { name: "Escrever testes" }
    end
    assert_equal "Escrever testes", Task.last.name
  end

  test "remove tarefa e suas dependências em cascata" do
    a = Task.create!(name: "A")
    b = Task.create!(name: "B")
    Dependency.create!(blocker: a, blocked: b)

    assert_difference ["Task.count", "Dependency.count"], -1 do
      delete task_path(a)
    end
  end

  test "cria uma dependência direcionada" do
    a = Task.create!(name: "A")
    b = Task.create!(name: "B")

    assert_difference "Dependency.count", 1 do
      post dependencies_path, params: { blocker_id: a.id, blocked_id: b.id }
    end
  end

  test "não duplica dependência existente" do
    a = Task.create!(name: "A")
    b = Task.create!(name: "B")
    Dependency.create!(blocker: a, blocked: b)

    assert_no_difference "Dependency.count" do
      post dependencies_path, params: { blocker_id: a.id, blocked_id: b.id }
    end
  end

  test "não cria laço (tarefa dependendo de si mesma)" do
    a = Task.create!(name: "A")

    assert_no_difference "Dependency.count" do
      post dependencies_path, params: { blocker_id: a.id, blocked_id: a.id }
    end
  end

  test "barra dependência que criaria um ciclo" do
    a = Task.create!(name: "A")
    b = Task.create!(name: "B")
    Dependency.create!(blocker: a, blocked: b) # a -> b

    # b -> a fecharia o ciclo a -> b -> a; deve ser barrada.
    assert_no_difference "Dependency.count" do
      post dependencies_path, params: { blocker_id: b.id, blocked_id: a.id }
    end
  end

  test "advance só libera tarefa com pré-requisitos concluídos" do
    a = Task.create!(name: "A")
    b = Task.create!(name: "B")
    Dependency.create!(blocker: a, blocked: b) # b depende de a

    patch advance_task_path(b) # ainda bloqueada
    assert b.reload.todo?

    a.done!
    patch advance_task_path(b) # agora liberada
    assert b.reload.doing?
  end

  test "advance_wave conclui a onda liberada" do
    a = Task.create!(name: "A")
    b = Task.create!(name: "B")
    Dependency.create!(blocker: a, blocked: b)

    post board_advance_wave_path # só A está liberada
    assert a.reload.done?
    assert b.reload.todo?

    post board_advance_wave_path # agora B fica liberada e é concluída
    assert b.reload.done?
  end
end
