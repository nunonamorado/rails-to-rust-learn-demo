require "test_helper"

class CommentTest < ActiveSupport::TestCase
  include ActionMailer::TestHelper

  test "requires a body" do
    comment = tickets(:printer).comments.new(author: users(:customer), body: " ")
    assert_not comment.valid?
    assert comment.errors.of_kind?(:body, :blank)
  end

  test "notifies the assignee when the requester comments" do
    assert_equal [ "ana@example.com" ], recipients_when_commenting(:printer, by: :customer)
  end

  test "notifies the requester when the assignee comments" do
    assert_equal [ "carla@example.com" ], recipients_when_commenting(:printer, by: :agent)
  end

  test "notifies both when another agent comments" do
    assert_equal [ "ana@example.com", "carla@example.com" ], recipients_when_commenting(:printer, by: :other_agent)
  end

  test "notifies nobody when the requester comments on an unassigned ticket" do
    assert_empty recipients_when_commenting(:vpn, by: :other_customer)
  end

  test "skips the email when the comment is gone before the job runs" do
    comment = comments(:roller)
    comment.notify_participants_later
    comment.destroy!
    assert_no_emails { perform_enqueued_jobs }
  end

  private
    def recipients_when_commenting(ticket, by:)
      comment = tickets(ticket).comments.create!(author: users(by), body: "Any news?")
      capture_emails { perform_enqueued_jobs { comment.notify_participants_later } }.flat_map(&:to).sort
    end
end
