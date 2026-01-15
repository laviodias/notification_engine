FactoryBot.define do
  factory :notification_event do
    aggregate_id { "" }
    event_type { "MyString" }
    data { "" }
    metadata { "" }
    sequence_number { "" }
  end
end
