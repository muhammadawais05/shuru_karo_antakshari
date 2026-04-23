# frozen_string_literal: true

module Api
  module V1
    class UsersController < ::ApplicationController
      skip_before_action :authenticate_user!, only: %i[ index update send_invitation send_notification upload_avatar]

      def index
        users = User.where.not(id: params[:user_id])
        if users.present?
          render json: users, each_serializer: ::UserSerializer, adapter: :json, status: 200
        else
          render json: { success: false, msg: "No user exists." }, status: 422
        end
      end

      def update
        @user = User.find_by_id(params[:id])

        if @user.update(update_params)
           render json: { success: true, data: @user }, status: 200
        else
           render json: { success: false, msg: "Failed to update user." }, status: 422
        end
      end

      def upload_avatar
        @user = User.find_by_id(params[:id])
        attach_avatar if params[:user][:avatar]

        if @user.save
          render json: { success: true, data: @user.as_json(methods: :avatar_path) }, status: 200
        else
          render json: { success: false, msg: "Failed to upload avatar." }, status: 422
        end
      end

      def send_notification
        user = User.find_by_id(params[:id])

        if user.present?
          PushNotification.new(user.id, params[:title], params[:message]).send_notifcation
          render json: { success: true, message: "Notification sent." }, status: 200
        else
          render json: { success: false, msg: "No user found." }, status: 422
        end
      end

      private

      def attach_avatar
        binary_data = Base64.decode64(params[:user][:avatar])

        temp_file = Tempfile.new(['image', '.png'])
        temp_file.binmode
        temp_file.write(binary_data)
        temp_file.rewind

        @user.avatar.attach(io: temp_file, filename: 'image.png', content_type: 'image/png')
      end

      def update_params
        params.require(:user).permit(:name, :username, :nickname, :phone_number, :avatar)
      end
    end
  end
end
