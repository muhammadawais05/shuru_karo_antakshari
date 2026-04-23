class User < ApplicationRecord
  devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable,
         :jwt_authenticatable, jwt_revocation_strategy: Devise::JWT::RevocationStrategies::Null

  has_many :songs, foreign_key: 'sender_id'
  has_many :host_games, class_name: 'Game', foreign_key: 'host_id'
  has_many :guest_games, class_name: 'Game', foreign_key: 'guest_id'

  has_one_attached :avatar, dependent: :destroy

  def avatar_path
    avatar.attached? ? avatar.url : nil
  end
end
