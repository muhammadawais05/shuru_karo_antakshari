# frozen_string_literal: true

module Api
  module V1
    class SongsController < ::ApplicationController
      skip_before_action :authenticate_user!, only: %i[ create update song_url ]

      def create
        @song = Song.new(create_params)
        store_audio_video_file

        if @song.save
          send_data_to_firebase
          PushNotification.new(params[:song][:receiver_id], "New Song Received", "A new song is ready for you!").send_notifcation
          render json: { success: true, data: @song }, status: 200
        else
          render json: { success: false, msg: "Failed to store song." }, status: 422
        end
      end

      def update
        @song = Song.find_by_id(params[:id])

        if @song.update(update_params)
          send_data_to_firebase
          PushNotification.new(params[:song][:receiver_id], "Song Challenged", "A song has been challenged by the oponent player!").send_notifcation
          render json: { success: true, data: @song }, status: 200
        else
          render json: { success: false, msg: "Failed to update the song." }, status: 422
        end
      end

      def song_url
        song = Song.where(sender_id: params[:sender_id], game_id: params[:game_id]).last

        if song.present? && song.audio_video_file.attached?
          audio_url = rails_blob_path(song.audio_video_file, only_path: true)
          render json: { success: true, song: { audio_video_url: audio_url, sender_id: song.sender_id, game_id: song.game_id } }, status: :ok
        else
          render json: { success: false, msg: "Song URL not found." }, status: :unprocessable_entity
        end
      end

      private

      def store_audio_video_file
        binary_data = Base64.decode64(params[:song][:audio_video_file])

        temp_file = Tempfile.new(['audio', '.mp4'])
        temp_file.binmode
        temp_file.write(binary_data)
        temp_file.rewind

        @song.audio_video_file.attach(io: temp_file, filename: 'audio.mp4', content_type: 'audio/mp4')
      end

      def send_data_to_firebase
        data = {
            song_id: @song.id,
            timer: @song.timer,
            game_id: @song.game_id,
            sender_id: @song.sender_id,
            challenged: @song.challenged,
            audio_video_file_path: @song.audio_video_file.attached? ? rails_blob_path(@song.audio_video_file, only_path: true) : ""
          }

        firebase = Firebase::Client.new(Rails.application.credentials.firebase_database_url)
        firebase.push("songs", data)
      end

      def create_params
        params.require(:song).permit(:sender_id, :game_id)
      end

      def update_params
        params.require(:song).permit(:challenged, :timer)
      end
    end
  end
end
