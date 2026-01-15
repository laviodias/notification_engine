class NotificationEvent < ApplicationRecord
  validates :aggregate_id, presence: true
  validates :event_type, presence: true
  validates :data, presence: true
  validates :sequence_number, presence: true
  validates :aggregate_id, uniqueness: { scope: :event_type, message: "event already exists" }
end
