source "https://rubygems.org"
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby "3.1.2"

gem 'aws-sdk-s3', '~> 1.143'
gem "rails", "~> 7.0.4"
gem "pg", "~> 1.4"
gem "puma", "~> 4.0"
gem 'devise'
gem 'devise-jwt'
gem 'fcm'
gem 'rack-cors'
gem 'firebase', '~> 0.2.6'
gem "image_processing", ">= 1.2"
gem "tzinfo-data", platforms: %i[ mingw mswin x64_mingw jruby ]
gem "bootsnap", require: false
gem 'active_model_serializers', '~> 0.10.13'

group :development, :test do
  gem "debug", platforms: %i[ mri mingw x64_mingw ]
  # Use console on exceptions pages [https://github.com/rails/web-console]
  gem "web-console"

  # Add speed badges [https://github.com/MiniProfiler/rack-mini-profiler]
  # gem "rack-mini-profiler"

  # Speed up commands on slow machines / big apps [https://github.com/rails/spring]
  # gem "spring"
  gem 'rvm1-capistrano3', require: false
  gem 'capistrano-bundler', require: false
  gem "capistrano", "~> 3.10", require: false
  gem "capistrano-rails", "~> 1.6", require: false
end
