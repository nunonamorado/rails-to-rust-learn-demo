class TicketsController < ApplicationController
  PER_PAGE = 25

  before_action :set_ticket, only: %i[ show edit update destroy ]
  before_action :require_agent, only: :destroy

  def index
    @status = params[:status] if Ticket.statuses.key?(params[:status])
    @page = params[:page].to_s.to_i.clamp(1, 10_000)

    tickets = Ticket.visible_to(current_user).includes(:requester, :assignee).newest_first
    tickets = tickets.where(status: @status) if @status

    # Fetch one extra row to know whether there is a next page.
    @tickets = tickets.offset((@page - 1) * PER_PAGE).limit(PER_PAGE + 1).to_a
    @next_page = @page + 1 if @tickets.size > PER_PAGE
    @tickets = @tickets.first(PER_PAGE)
  end

  def show
    @comment = Comment.new
  end

  def new
    @ticket = Ticket.new
  end

  def create
    @ticket = Ticket.new(ticket_params)
    @ticket.requester = current_user

    if @ticket.save
      redirect_to @ticket, notice: "Ticket created."
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @ticket.update(ticket_params)
      redirect_to @ticket, notice: "Ticket updated.", status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @ticket.destroy!
    redirect_to tickets_path, notice: "Ticket deleted.", status: :see_other
  end

  private
    def set_ticket
      @ticket = Ticket.visible_to(current_user).find(params[:id])
    end

    def require_agent
      head :forbidden unless current_user.agent?
    end

    # Customers describe the problem; triage fields belong to agents.
    def ticket_params
      permitted = %i[ title description ]
      permitted += %i[ status priority assignee_id ] if current_user.agent?
      params.expect(ticket: permitted)
    end
end
