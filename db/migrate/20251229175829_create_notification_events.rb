class CreateNotificationEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :notification_events do |t|
      t.uuid :aggregate_id
      t.string :event_type
      t.jsonb :data
      t.jsonb :metadata
      t.bigint :sequence_number

      t.timestamps
    end
    add_index :notification_events, :aggregate_id
    add_index :notification_events, :event_type
    add_index :notification_events, [ :aggregate_id, :event_type ], unique: true
  end
end
