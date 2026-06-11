# Rede de exemplo para a simulação de propagação (um boato se espalhando).
#
# As pessoas estão organizadas em 3 grupos ("panelinhas") ligados por poucas
# pontes — assim o BFS se espalha em várias ondas bem visíveis na tela.
# As coordenadas x / y posicionam cada nó dentro do SVG (viewBox 0 0 960 620).

Connection.delete_all
Person.delete_all

people = {
  # Grupo da esquerda
  "Ana"     => [140, 160],
  "Bruno"   => [270, 110],
  "Carla"   => [110, 300],
  "Diego"   => [280, 300],
  "Elena"   => [180, 450],
  # Ponte esquerda -> centro
  "Rafa"    => [350, 220],
  # Grupo do centro
  "Felipe"  => [450, 140],
  "Gabi"    => [580, 200],
  "Hugo"    => [430, 330],
  "Igor"    => [580, 360],
  "Julia"   => [480, 480],
  # Ponte centro -> direita
  "Sofia"   => [650, 300],
  # Grupo da direita
  "Lucas"   => [720, 160],
  "Marina"  => [860, 130],
  "Nina"    => [720, 330],
  "Otavio"  => [870, 320],
  "Paula"   => [800, 470]
}

records = people.map do |name, (x, y)|
  [name, Person.create!(name: name, x: x, y: y)]
end.to_h

edges = [
  # Grupo da esquerda
  %w[Ana Bruno], %w[Ana Carla], %w[Bruno Diego],
  %w[Carla Diego], %w[Carla Elena], %w[Diego Elena],
  # Ponte esquerda -> centro
  %w[Bruno Rafa], %w[Rafa Felipe],
  # Grupo do centro
  %w[Felipe Gabi], %w[Felipe Hugo], %w[Gabi Igor],
  %w[Hugo Igor], %w[Hugo Julia], %w[Igor Julia],
  # Ponte centro -> direita
  %w[Igor Sofia], %w[Sofia Lucas], %w[Sofia Nina],
  # Grupo da direita
  %w[Lucas Marina], %w[Lucas Nina], %w[Nina Otavio],
  %w[Nina Paula], %w[Otavio Paula], %w[Marina Otavio]
]

edges.each do |a, b|
  Connection.create!(person_a: records.fetch(a), person_b: records.fetch(b))
end

puts "Criadas #{Person.count} pessoas e #{Connection.count} conexões."
