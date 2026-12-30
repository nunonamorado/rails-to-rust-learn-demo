require "test_helper"

class CommentsControllerTest < ActionDispatch::IntegrationTest
  include ActionMailer::TestHelper

  test "adds a comment and queues the email" do
    sign_in_as users(:customer)

    assert_enqueued_emails 1 do
      post ticket_comments_path(tickets(:printer)), params: { comment: { body: "Any news?" } }
    end
    assert_redirected_to ticket_path(tickets(:printer))

    comment = Comment.order(:id).last
    assert_equal [ "Any news?", users(:customer) ], [ comment.body, comment.author ]
  end

  test "rejects a blank comment without emailing anyone" do
    sign_in_as users(:customer)

    assert_no_enqueued_emails do
      post ticket_comments_path(tickets(:printer)), params: { comment: { body: "" } }
    end
    assert_response :unprocessable_content
    assert_select "#errors li", text: "Body can't be blank"
  end

  test "customers cannot comment on someone else's ticket" do
    sign_in_as users(:customer)

    assert_no_difference "Comment.count" do
      post ticket_comments_path(tickets(:vpn)), params: { comment: { body: "Hi" } }
    end
    assert_response :not_found
  end
end
