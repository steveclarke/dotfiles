class ProjectsController < ApplicationController
  def index
    render inertia: "Projects/Index", props: { projects: Project.order(:name).as_json(only: %i[id name]) }
  end

  def show
    project = Project.find(params[:id])
    tasks = project.tasks.order(:position)
    tasks = tasks.where("title ILIKE ?", "%#{Task.sanitize_sql_like(params[:filter])}%") if params[:filter].present?

    render inertia: "Projects/Show", props: {
      project: project.as_json(only: %i[id name]),
      tasks: tasks.as_json(only: %i[id title done due_on]),
      members: project.members.as_json(only: %i[id name]),
      filter: params[:filter].to_s
    }
  end
end
