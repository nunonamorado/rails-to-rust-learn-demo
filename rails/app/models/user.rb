class User < ApplicationRecord
  has_secure_password

  has_many :sessions, dependent: :destroy
  has_many :requested_tickets, class_name: "Ticket", foreign_key: :requester_id, inverse_of: :requester, dependent: :restrict_with_error
  has_many :assigned_tickets, class_name: "Ticket", foreign_key: :assignee_id, inverse_of: :assignee, dependent: :nullify
  has_many :comments, foreign_key: :author_id, inverse_of: :author, dependent: :restrict_with_error

  enum :role, { customer: "customer", agent: "agent" }, validate: true

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :name, presence: true
  validates :email_address, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
end
