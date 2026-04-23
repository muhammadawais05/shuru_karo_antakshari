class Song < ApplicationRecord
  belongs_to :game
  belongs_to :sender, class_name: 'User', foreign_key: 'sender_id'

  has_one_attached :audio_video_file, dependent: :destroy
end
