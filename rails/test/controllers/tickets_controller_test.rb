require "test_helper"

class TicketsControllerTest < ActionDispatch::IntegrationTest
  test "sends visitors to the login page, then back where they were going" do
    get ticket_path(tickets(:printer))
    assert_redirected_to new_session_path

    post session_path, params: { email_address: "carla@example.com", password: "password" }
    assert_redirected_to ticket_url(tickets(:printer))
  end

  test "customers list only their own tickets" do
    sign_in_as users(:customer)
    get tickets_path
    assert_select "li a", text: "Printer is jammed"
    assert_select "li a", text: "Cannot connect to the VPN", count: 0
  end

  test "agents list all tickets and can filter by status" do
    sign_in_as users(:agent)
    get tickets_path
    assert_select "li a", count: 2

    get tickets_path(status: "in_progress")
    assert_select "li a", count: 1, text: "Printer is jammed"
  end

  test "lists 25 tickets per page" do
    24.times { |n| Ticket.create!(title: "Ticket #{n}", description: "x", requester: users(:customer)) }
    sign_in_as users(:agent)

    get tickets_path
    assert_select "li a", count: 25
    assert_select "a", text: "Older"

    get tickets_path(page: 2)
    assert_select "li a", count: 1
    assert_select "a", text: "Older", count: 0
  end

  test "customers cannot reach someone else's ticket" do
    sign_in_as users(:customer)
    get ticket_path(tickets(:vpn))
    assert_response :not_found

    patch ticket_path(tickets(:vpn)), params: { ticket: { title: "Hacked" } }
    assert_response :not_found
    assert_equal "Cannot connect to the VPN", tickets(:vpn).reload.title
  end

  test "customers create tickets for themselves and cannot triage them" do
    sign_in_as users(:customer)
    post tickets_path, params: { ticket: { title: "Mouse", description: "Broken", priority: "high", requester_id: users(:agent).id } }

    ticket = Ticket.newest_first.first
    assert_redirected_to ticket_path(ticket)
    assert_equal users(:customer), ticket.requester
    assert_predicate ticket, :priority_normal?
  end

  test "shows the errors of an invalid ticket" do
    sign_in_as users(:customer)
    assert_no_difference "Ticket.count" do
      post tickets_path, params: { ticket: { title: "", description: "Broken" } }
    end
    assert_response :unprocessable_content
    assert_select "#errors li", text: "Title can't be blank"
  end

  test "agents triage tickets" do
    sign_in_as users(:agent)
    get edit_ticket_path(tickets(:vpn))
    assert_response :success

    patch ticket_path(tickets(:vpn)), params: { ticket: { status: "in_progress", priority: "high", assignee_id: users(:other_agent).id } }
    assert_redirected_to ticket_path(tickets(:vpn))
    ticket = tickets(:vpn).reload
    assert_equal [ "in_progress", "high", users(:other_agent) ], [ ticket.status, ticket.priority, ticket.assignee ]
  end

  test "only agents delete tickets" do
    sign_in_as users(:customer)
    assert_no_difference("Ticket.count") { delete ticket_path(tickets(:printer)) }
    assert_response :forbidden

    sign_in_as users(:agent)
    assert_difference("Ticket.count", -1) { delete ticket_path(tickets(:printer)) }
    assert_redirected_to tickets_path
  end

  test "escapes HTML written by users" do
    tickets(:printer).update!(description: "<script>alert(1)</script>")
    sign_in_as users(:agent)
    get ticket_path(tickets(:printer))
    assert_includes response.body, "&lt;script&gt;alert(1)&lt;/script&gt;"
  end
end
