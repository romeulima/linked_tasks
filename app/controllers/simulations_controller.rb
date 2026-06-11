class SimulationsController < ApplicationController
  def show
    @people = Person.order(:id).to_a
    @connections = Connection.includes(:person_a, :person_b).to_a
    @source = Person.find_by(id: params[:source_id])

    if @source
      graph = Graph.from_database
      @distances = graph.bfs(@source.id) # { id => distância (nº de ondas) }
      @max_distance = @distances.values.max || 0
      @unreachable = @people.reject { |p| @distances.key?(p.id) }
    else
      @distances = {}
      @max_distance = 0
      @unreachable = []
    end
  end
end
