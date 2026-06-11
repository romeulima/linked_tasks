Rails.application.routes.draw do
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Edição do grafo (tarefas e dependências) e mudança de status no Kanban.
  resources :tasks, only: [:create, :destroy] do
    member do
      patch :advance # avança o status: todo -> doing -> done
      patch :regress # recua o status:  done -> doing -> todo
    end
  end
  resources :dependencies, only: [:create, :destroy]

  # Ações do quadro como um todo (rodam o algoritmo sobre o grafo inteiro).
  post "board/advance_wave", to: "board#advance_wave" # conclui a onda liberada (1 passo do Kahn)
  post "board/reset",        to: "board#reset"        # volta tudo para "todo"

  # Defines the root path route ("/")
  root "board#show"
end
