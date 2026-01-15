class NotificationRequestedConsumer < ApplicationConsumer
  def consume
    messages.each do |message|
      payload = message.payload
      puts "Processing notification for: #{payload['email']}"
      begin
        event = NotificationEvent.create!(
          aggregate_id: payload["id"],
            event_type: "NotificationProcessed",
            data: payload
          )
      rescue ActiveRecord::RecordInvalid => e
        Karafka.logger.error "Validation error: #{e.message}"
      rescue ActiveRecord::RecordNotUnique => e
        Karafka.logger.error "Record not unique: #{e.message}"
      end

      Karafka.producer.produce_async(
        topic: "notification_events",
        payload: {
          event_id: event.id,
          status: "dispatched_to_provider",
          timestamp: Time.current
        }.to_json
      )
    end
  end
end
