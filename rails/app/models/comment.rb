class Comment < ApplicationRecord
  belongs_to :ticket
  belongs_to :author, class_name: "User"

  validates :body, presence: true

  # Emails the requester and the assignee, except whoever wrote the comment.
  # One background job per recipient, so a retry never emails someone twice.
  def notify_participants_later
    (ticket.participants - [ author ]).each do |recipient|
      CommentMailer.with(comment: self, recipient: recipient).new_comment.deliver_later
    end
  end
end
