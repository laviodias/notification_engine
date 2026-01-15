class NotificationsController < ApplicationController
  def create
    Karafka.producer.produce_sync(
      topic: "notification_requested",
      payload: { id: SecureRandom.uuid, email: params[:email] || "user@test.com" }.to_json
    )

    head :ok
  end

  def index
    @notifications = NotificationEvent.all
    render json: @notifications
  end
end
