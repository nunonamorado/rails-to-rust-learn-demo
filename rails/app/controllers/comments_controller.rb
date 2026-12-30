class CommentsController < ApplicationController
  def create
    @ticket = Ticket.visible_to(current_user).find(params[:ticket_id])
    @comment = Comment.new(comment_params)
    @comment.ticket = @ticket
    @comment.author = current_user

    if @comment.save
      @comment.notify_participants_later
      redirect_to @ticket, notice: "Comment added."
    else
      render "tickets/show", status: :unprocessable_content
    end
  end

  private
    def comment_params
      params.expect(comment: [ :body ])
    end
end
