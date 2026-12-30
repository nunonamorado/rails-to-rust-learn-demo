require "test_helper"

class CommentMailerTest < ActionMailer::TestCase
  test "new_comment" do
    ticket = tickets(:printer)
    mail = CommentMailer.with(comment: comments(:roller), recipient: users(:customer)).new_comment

    assert_equal "[Ticket ##{ticket.id}] New comment on Printer is jammed", mail.subject
    assert_equal [ "carla@example.com" ], mail.to
    [ mail.text_part, mail.html_part ].each do |part|
      assert_includes part.decoded, "Ana Agent"
      assert_includes part.decoded, "I ordered a new roller."
      assert_includes part.decoded, "http://example.com/tickets/#{ticket.id}"
    end
  end
end
