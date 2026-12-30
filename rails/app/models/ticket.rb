class Ticket < ApplicationRecord
  belongs_to :requester, class_name: "User"
  belongs_to :assignee, class_name: "User", optional: true
  has_many :comments, dependent: :destroy

  enum :status, { open: "open", in_progress: "in_progress", resolved: "resolved" }, prefix: true, validate: true
  enum :priority, { low: "low", normal: "normal", high: "high" }, prefix: true, validate: true

  validates :title, presence: true, length: { maximum: 120 }
  validates :description, presence: true
  validate :assignee_is_an_agent

  scope :newest_first, -> { order(created_at: :desc, id: :desc) }

  # Agents work on every ticket; customers only see the ones they opened.
  def self.visible_to(user)
    user.agent? ? all : where(requester: user)
  end

  def participants
    [ requester, assignee ].compact.uniq
  end

  private
    def assignee_is_an_agent
      errors.add(:assignee, "must be an agent") if assignee && !assignee.agent?
    end
end
