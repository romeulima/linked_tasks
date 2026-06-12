class TasksController < ApplicationController
  def create
    Task.create(name: params[:name].presence || "Sem nome")
    redirect_to root_path
  end

  # dependent: :destroy remove também as dependências do vértice.
  def destroy
    Task.find(params[:id]).destroy
    redirect_to root_path
  end

  # todo só sai de "todo" se todos os pré-requisitos estiverem "done".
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

  # Reabrir um "done" exige que nenhum dependente já tenha começado.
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
