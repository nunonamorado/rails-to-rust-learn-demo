class CommentMailer < ApplicationMailer
  def new_comment
    @comment = params[:comment]
    @recipient = params[:recipient]
    @ticket = @comment.ticket

    mail to: @recipient.email_address, subject: "[Ticket ##{@ticket.id}] New comment on #{@ticket.title}"
  end
end
