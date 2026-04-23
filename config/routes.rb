Rails.application.routes.draw do
    devise_for :users, path: '', path_names: {
      sign_in: 'login',
      sign_out: 'logout',
      registration: 'signup'
    },
    controllers: {
      sessions: 'api/v1/sessions',
      passwords: 'api/v1/passwords',
      registrations: 'api/v1/registrations'
    }

    namespace :api, defaults: { format: 'json' } do
      namespace :v1 do
        resources :users, only: %i[index update] do
          put :upload_avatar, on: :member
          get :send_notification, on: :member
        end
        resources :games, only: %i[index create update] do
          put :game_invite_response, on: :collection
          get :validate_game_status, on: :member
          get :game_invitations, on: :collection
          put :terminate_game, on: :member
          put :update_points_limit, on: :collection
        end
        resources :songs, only: %i[create update] do
          get :song_url, on: :collection
        end
      end
    end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Defines the root path route ("/")
  # root "articles#index"
end
