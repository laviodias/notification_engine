class NotificationEventsConsumer < ApplicationConsumer
  def consume
    messages.each do |message|
      puts "Event registered: #{message.payload}"
      begin
        NotificationEvent.create!(data: message.payload, event_type: "NotificationFinished", aggregate_id: message.payload["id"])
      rescue ActiveRecord::RecordInvalid => e
        Karafka.logger.error "Validation error: #{e.message}"
      rescue ActiveRecord::RecordNotUnique => e
        Karafka.logger.error "Duplicate event ignored: #{e.message}"
      end
    end
  end
end
