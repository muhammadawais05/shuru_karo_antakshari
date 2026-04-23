class GameSerializer < ActiveModel::Serializer
  attributes :id, :host_id, :guest_id, :host_score, :guest_score, :status, :game_status, :host_name, :guest_name, :host_avatar_path, :guest_avatar_path, :invitation_accepted, :last_song

  def host_name
    object.host.username if object.host.present?
  end

  def guest_name
    object.guest.username if object.guest.present?
  end

  def host_avatar_path
    object.host.avatar.url if object.host.present? && object.host.avatar.present?
  end

  def guest_avatar_path
    object.guest.avatar.url if object.guest.present? && object.guest.avatar.present?
  end

  def invitation_accepted
    object.status === "ongoing"
  end

  def last_song
    last_song = object.songs.last
    return nil unless last_song.present?

    song_data = {
      id: last_song.id,
      timer: last_song.timer,
      sender_id: last_song.sender_id,
      challenged: last_song.challenged,
      audio_video_file_url: Rails.application.routes.url_helpers.rails_blob_path(last_song.audio_video_file, only_path: true),
    }
    song_data
  end

  def game_status
    case object.status.to_sym
    when :pending
      "Game invitation is not accepted yet."
    when :ongoing
      "Game is in progress."
    when :completed
      "Game is completed."
    when :terminated
      "Game is terminated by host."
    else
      "Invitation is rejected."
    end
  end
end
