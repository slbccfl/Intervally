class Task < ApplicationRecord
    # Links the task back to its parent view
    belongs_to :view
    # Validations that title and due date are present when creating or updating a task
    validates :title, presence: true
    validates :due_on, presence: true
    validates :priority, presence: true, inclusion: { in: 1..5 }
    validates :cycle, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true

    scope :sorted_by_urgency, -> { sort_by(&:urgency_sort_key) }

    def recurring?
      cycle.to_i.positive?
    end

    def urgency_sort_key
        # AI-assisted (Claude, Anthropic): one-time task ranking.
        # A one-time task counts as a 7-day cycle before its due date and a 1-day cycle once due.
        days_until_due = due_on ? (due_on - Date.current).to_i : 0
        recurring = recurring?
        assumed_cycle = days_until_due.positive? ? 7 : 1
        due_ratio = days_until_due.fdiv(recurring ? cycle.to_i : assumed_cycle)

        [ completed? ? 1 : 0, priority.to_i, due_ratio, recurring ? 0 : 1, due_on ]
    end
end
