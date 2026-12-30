require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "downcases and strips email_address" do
    user = User.new(email_address: " DOWNCASED@EXAMPLE.COM ")
    assert_equal("downcased@example.com", user.email_address)
  end

  test "is a customer by default" do
    assert_predicate User.new, :customer?
  end

  test "requires a name, a valid email and a known role" do
    user = User.new(name: "", email_address: "nope", role: "boss", password: "password")
    assert_not user.valid?
    assert_equal %i[ email_address name role ], user.errors.attribute_names.sort
  end

  test "rejects a duplicate email regardless of case" do
    user = User.new(name: "Ana", email_address: "ANA@example.com", password: "password")
    assert_not user.valid?
    assert user.errors.of_kind?(:email_address, :taken)
  end
end
