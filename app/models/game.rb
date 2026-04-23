class Game < ApplicationRecord
  belongs_to :host, class_name: 'User', foreign_key: 'host_id'
  belongs_to :guest, class_name: 'User', foreign_key: 'guest_id'

  has_many :songs, dependent: :destroy

  enum status: {pending: 0, ongoing: 1, completed: 2, rejected: 3, terminated: 4}
end
