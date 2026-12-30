require "test_helper"

class TicketTest < ActiveSupport::TestCase
  test "starts open, normal and unassigned" do
    ticket = Ticket.create!(title: "Help", description: "Please", requester: users(:customer))
    assert_predicate ticket, :status_open?
    assert_predicate ticket, :priority_normal?
    assert_nil ticket.assignee
  end

  test "requires title, description and requester" do
    ticket = Ticket.new
    assert_not ticket.valid?
    assert_equal %i[ description requester title ], ticket.errors.attribute_names.sort
  end

  test "limits the title to 120 characters" do
    assert tickets(:vpn).update(title: "a" * 120)
    assert_not tickets(:vpn).update(title: "a" * 121)
  end

  test "rejects unknown status and priority" do
    ticket = tickets(:vpn)
    assert_not ticket.update(status: "lost", priority: "extreme")
    assert_equal %i[ priority status ], ticket.errors.attribute_names.sort
  end

  test "can only be assigned to an agent" do
    assert tickets(:vpn).update(assignee: users(:agent))
    assert_not tickets(:vpn).update(assignee: users(:customer))
  end

  test "agents see every ticket, customers only their own" do
    assert_equal Ticket.all.to_set, Ticket.visible_to(users(:agent)).to_set
    assert_equal [ tickets(:printer) ], Ticket.visible_to(users(:customer))
  end

  test "deletes its comments" do
    assert_difference "Comment.count", -1 do
      tickets(:printer).destroy!
    end
  end
end
