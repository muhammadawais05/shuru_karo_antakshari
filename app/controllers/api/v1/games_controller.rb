# frozen_string_literal: true

module Api
  module V1
    class GamesController < ::ApplicationController
      before_action :check_game_count, only: %i[create]
      before_action :check_duplication_invite, only: %i[create]
      skip_before_action :authenticate_user!, only: %i[ index create update game_invite_response game_invitations terminate_game validate_game_status update_points_limit ]

      def index
        games = Game.where('host_id = :player_id OR guest_id = :player_id', player_id: params[:player_id]).where(status: [:pending, :ongoing, :completed])

        if games.present?
          render json: games, each_serializer: ::GameSerializer, adapter: :json, status: 200
        else
          render json: { success: false, msg: "No game found." }, status: 422
        end
      end

      def create
        game = Game.new(create_params)

        if game.save
          game_invite_notification
          render json: { success: true, data: game }, status: 200
        else
          render json: { success: false, msg: "Failed to creare game." }, status: 422
        end
      end

      def update
        @game = Game.find_by_id(params[:id])

        if @game.update(update_params)
          if params[:game][:host_score] || params[:game][:guest_score]
            send_data_to_firebase_db
            check_game_status
            PushNotification.new(params[:game][:host_score] ? @game.host_id : @game.guest_id, "Point Earned", "Your opponent accepted the song, so you've earned a point as a reward.").send_notifcation
          end
          render json: { success: true, data: @game }, status: 200
        else
          render json: { success: false, msg: "Failed to update the game." }, status: 422
        end
      end

      def game_invitations
        game_invitations = Game.where(guest_id: params[:guest_id], status: 0)

        if game_invitations.present?
          render json: game_invitations, each_serializer: ::GameSerializer, adapter: :json, status: 200
        else
          render json: { success: false, msg: "No game invitations found." }, status: 422
        end
      end

      def terminate_game
        @game = Game.find_by_id(params[:id])

        if @game.update(status: 4)
          PushNotification.new(params[:game][:receiver_id], "Game Ended", "Host has terminated the game.").send_notifcation
          render json: { success: true, msg: "Game terminated successfully." }, status: 200
        else
          render json: { success: false, msg: "Failed to terminated the game." }, status: 422
        end
      end

      def update_points_limit
        games = Game.where(host_id: params[:game][:user_id])

        if games.present?
          games.update(points_limit_params)
          render json: { success: true, msg: "Games points limit updated successfully." }, status: 200
        else
          render json: { success: false, msg: "No game found." }, status: 422
        end
      end

      def validate_game_status
        @game = Game.find_by_id(params[:id])

        if @game.present?
          check_game_status
          render json: { success: true, msg: "Game status checked.", game_status: @game.status }, status: 200
        else
          render json: { success: false, msg: "No game found." }, status: 422
        end
      end

      def game_invite_response
        game = Game.where(host_id: params[:game][:host_id], guest_id: params[:game][:guest_id], status: 0).first

        if game.present? && game.update(status: params[:game][:status])
          invite_acceptance_notification
          render json: { success: true, msg: "Game Invitation response updated successfully." }, status: 200
        else
          render json: { success: false, msg: "No game invitation found." }, status: 422
        end
      end

      private

      def send_data_to_firebase_db
        data = {
          game_id: @game.id,
          description: "Game updated."
        }
        firebase = Firebase::Client.new(Rails.application.credentials.firebase_database_url)
        firebase.push("songs", data)
      end

      def check_game_status
        return unless params[:game][:player_id].to_i === @game.host_id

        if @game.host_score >= @game.target_score || @game.guest_score >= @game.target_score
          @game.update(status: 2)
          send_data_to_firebase_db
          PushNotification.new(@game.host_id, "Game Completed!", "Please check the result on the game screen.").send_notifcation
          PushNotification.new(@game.guest_id, "Game Completed!", "Please check the result on the game screen.").send_notifcation
        end
      end

      def invite_acceptance_notification
        host = User.find_by_id(params[:game][:host_id])
        guest = User.find_by_id(params[:game][:guest_id])
        notification_message = params[:game][:status] == 1 ? "#{guest.username} has accepted the game invitation." : "#{guest.username} has rejected the game invitation."

        PushNotification.new(host.id, "Game Invite Status", notification_message).send_notifcation
      end

      def game_invite_notification
        host = User.find_by_id(params[:game][:host_id])
        guest = User.find_by_id(params[:game][:guest_id])
        PushNotification.new(guest.id, "Game Invite", "#{host.username} has sent game invitation.").send_notifcation
      end

      def check_game_count
        games = Game.where(host_id: params[:game][:host_id], status: [0, 1])

        if games.present? && games.count >= 3
          render json: { success: false, msg: "The game invitation limit has been reached." }, status: 422
        end
      end

      def check_duplication_invite
        duplicate_game_invite = Game.where(host_id: params[:game][:host_id], guest_id: params[:game][:guest_id], status: 0)
        return unless duplicate_game_invite.present?

        render json: { success: false, msg: "Invitation already sent." }, status: 422
      end

      def points_limit_params
        params.require(:game).permit(:target_score)
      end

      def create_params
        params.require(:game).permit(:host_id, :guest_id, :status)
      end

      def update_params
        params.require(:game).permit(:status, :host_score, :guest_score)
      end
    end
  end
end
