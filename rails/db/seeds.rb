# Demo data for development and the later Rails vs Rust comparison. Safe to run twice.
# These accounts share a public password, so production needs an explicit SEED_PASSWORD.
password = Rails.env.production? ? ENV.fetch("SEED_PASSWORD") : ENV.fetch("SEED_PASSWORD", "password")

people = {
  "ana@example.com" => [ "Ana Agent", "agent" ],
  "rui@example.com" => [ "Rui Agent", "agent" ],
  "carla@example.com" => [ "Carla Customer", "customer" ],
  "diogo@example.com" => [ "Diogo Customer", "customer" ]
}.map do |email, (name, role)|
  User.find_or_create_by!(email_address: email) do |user|
    user.name = name
    user.role = role
    user.password = password
  end
end
ana, rui, carla, diogo = people

if Ticket.none?
  printer = Ticket.create!(title: "Printer on floor 2 is jammed", priority: "high", status: "in_progress",
    description: "It shows error E04 after every page.\n\nTurning it off and on did not help.", requester: carla, assignee: ana)
  printer.comments.create!(author: ana, body: "Thanks, I ordered a new roller. It arrives tomorrow.")
  printer.comments.create!(author: carla, body: "Great, we will use floor 3 until then.")

  Ticket.create!(title: "Cannot connect to the VPN", description: "It times out since this morning.", requester: diogo)

  Ticket.create!(title: "New laptop for a new hire", priority: "low", status: "resolved",
    description: "She starts on Monday and needs the standard setup.", requester: diogo, assignee: rui)
end
