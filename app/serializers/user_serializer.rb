class UserSerializer < ActiveModel::Serializer
  attributes :id, :email, :name, :username, :phone_number, :nickname, :device_id, :avatar

  def avatar
    object.avatar.attached? ? object.avatar.url : nil
  end
end
