# frozen_string_literal: true

class KarafkaApp < Karafka::App
  setup do |config|
    config.kafka = { 'bootstrap.servers': ENV.fetch('KAFKA_BROKERS', 'kafka:9092') }
    config.client_id = 'notification_engine'
    config.concurrency = 2
  end

  routes.draw do
    topic :notification_requested do
      consumer NotificationRequestedConsumer
      dead_letter_queue(topic: 'notification_requested_errors', max_retries: 3)
    end

    topic :notification_events do
      consumer NotificationEventsConsumer
      dead_letter_queue(topic: 'notification_events_errors', max_retries: 3)
    end
  end
end
