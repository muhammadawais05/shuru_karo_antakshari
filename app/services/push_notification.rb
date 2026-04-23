class PushNotification
  def initialize(receiver_id, title, body, data = {})
    @body = body
    @data = data
    @title = title
    @receiver_id = receiver_id
  end

  def send_notifcation
    receiver = User.find_by_id(@receiver_id)
    fcm_client = build_notification_obj
    fcm_client.send(receiver.device_id, notification_options)
  end

  private

  def build_notification_obj
    FCM.new(Rails.application.credentials.fcm_server_key)
  end

  def notification_options
    { priority: 'high',
      data: @data,
      notification: {
        title: @title,
        body: @body,
        sound: 'default'
      }
    }
  end

end
