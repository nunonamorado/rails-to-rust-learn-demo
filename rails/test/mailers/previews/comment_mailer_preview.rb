# Preview at http://localhost:3000/rails/mailers/comment_mailer
class CommentMailerPreview < ActionMailer::Preview
  def new_comment
    comment = Comment.first!
    CommentMailer.with(comment: comment, recipient: comment.ticket.requester).new_comment
  end
end
