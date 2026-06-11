class TasksController < ApplicationController
  # Cria um novo VÉRTICE (tarefa).
  def create
    Task.create(name: params[:name].presence || "Sem nome")
    redirect_to root_path
  end

  # Remove o vértice (e, por dependent: :destroy, todas as dependências dele).
  def destroy
    Task.find(params[:id]).destroy
    redirect_to root_path
  end

  # Avança o status respeitando o invariante do grafo:
  # uma tarefa só pode SAIR de "todo" se todos os pré-requisitos estiverem "done".
  def advance
    task = Task.find(params[:id])

    if task.todo?
      if task.available?
        task.doing!
      else
        flash[:alert] = "\"#{task.name}\" ainda tem pré-requisitos não concluídos."
      end
    elsif task.doing?
      task.done!
    end

    redirect_to root_path
  end

  # Recua o status. Ao tirar uma tarefa de "done" precisamos preservar o
  # invariante: nenhum dependente pode estar em andamento se este pré-requisito
  # deixou de estar concluído.
  def regress
    task = Task.find(params[:id])

    if task.done?
      if task.dependents.all?(&:todo?)
        task.doing!
      else
        flash[:alert] = "Não dá para reabrir \"#{task.name}\": tarefas que dependem dela já começaram."
      end
    elsif task.doing?
      task.todo!
    end

    redirect_to root_path
  end
end
