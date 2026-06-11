require "test_helper"

class GraphEditingTest < ActionDispatch::IntegrationTest
  test "cria uma pessoa no ponto clicado" do
    assert_difference "Person.count", 1 do
      post people_path, params: { name: "Zeca", x: 100, y: 200 }
    end
    zeca = Person.last
    assert_equal "Zeca", zeca.name
    assert_equal [100, 200], [zeca.x, zeca.y]
  end

  test "remove pessoa e suas conexões em cascata" do
    a = Person.create!(name: "A", x: 1, y: 1)
    b = Person.create!(name: "B", x: 2, y: 2)
    Connection.create!(person_a: a, person_b: b)

    assert_difference ["Person.count", "Connection.count"], -1 do
      delete person_path(a)
    end
  end

  test "conecta duas pessoas" do
    a = Person.create!(name: "A", x: 1, y: 1)
    b = Person.create!(name: "B", x: 2, y: 2)

    assert_difference "Connection.count", 1 do
      post connections_path, params: { person_a_id: a.id, person_b_id: b.id }
    end
  end

  test "não duplica conexão existente (mesmo invertendo a ordem)" do
    a = Person.create!(name: "A", x: 1, y: 1)
    b = Person.create!(name: "B", x: 2, y: 2)
    Connection.create!(person_a: a, person_b: b)

    assert_no_difference "Connection.count" do
      post connections_path, params: { person_a_id: b.id, person_b_id: a.id }
    end
  end

  test "não cria laço (pessoa consigo mesma)" do
    a = Person.create!(name: "A", x: 1, y: 1)

    assert_no_difference "Connection.count" do
      post connections_path, params: { person_a_id: a.id, person_b_id: a.id }
    end
  end
end
