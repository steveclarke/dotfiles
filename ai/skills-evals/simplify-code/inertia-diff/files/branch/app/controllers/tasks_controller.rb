class TasksController < ApplicationController
  def index
    project = Project.find(params[:project_id])
    render json: project.tasks.order(:position).as_json(only: %i[id title done due_on])
  end

  def update
    task.update!(task_params)
    redirect_back_or_to project_path(task.project)
  end

  def destroy
    task.destroy!
    redirect_back_or_to project_path(task.project)
  end

  private

  def task
    @task ||= Task.find(params[:id])
  end

  def task_params
    params.require(:task).permit(:title, :done, :due_on)
  end
end
