require "solid_queue_monitor"

Rails.application.routes.draw do
  apipie
  devise_for :users, controllers: { registrations: "users/registrations" }

  authenticate :user, ->(u) { u.admin? } do
    mount Avo::Engine, at: "/avo"
    mount SolidQueueMonitor::Engine, at: "/solid_queue"
  end

  resources :inboxes do
    collection do
      patch :bulk_archive
      patch :bulk_unarchive
      patch :bulk_process
      delete :bulk_destroy
    end
    member do
      patch :archive
      patch :unarchive
      patch :process_item, path: "process"
    end
  end

  resources :workflows
  resources :tags
  resources :feeds do
    collection do
      post :fetch
    end
  end
  resources :feed_categories
  resources :feed_imports, only: %i[new create show]

  namespace :settings do
    resource :api_token, only: %i[show update]
  end

  namespace :api do
    namespace :v1 do
      resources :inboxes, only: %i[index show create] do
        member do
          patch :archive
          patch :unarchive
        end
      end
      resources :tags, only: %i[index]
    end
  end

  root to: redirect("/inboxes")

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
end
