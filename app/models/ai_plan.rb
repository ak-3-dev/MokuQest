class AiPlan < ApplicationRecord
  belongs_to :user
  belongs_to :quest

  has_many :ai_tasks, dependent: :destroy

  validates :goal, presence: true
  validates :period, presence: true
  validates :level, presence: true

  def period_days
    period == "今日" ? 1 : period.to_i
  end

  def completed_days_count
    ai_tasks
      .group(:day)
      .having("COUNT(*) = SUM(CASE WHEN completed = 1 THEN 1 ELSE 0 END)")
      .count
      .size
  end
end
