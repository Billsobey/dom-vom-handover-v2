Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "clearing#start"
  
  # Clearing wizard flow
  get 'clearing/start', to: 'clearing#start', as: :clearing_start
  post 'clearing/triage_residency', to: 'clearing#triage_residency', as: :clearing_triage_residency
  get 'clearing/triage_residency', to: 'clearing#triage_residency'
  post 'clearing/triage_main', to: 'clearing#triage_main', as: :clearing_triage_main
  get 'clearing/triage_main', to: 'clearing#triage_main'
  get 'clearing/level_select', to: 'clearing#level_select', as: :clearing_level_select
  post 'clearing/level_select', to: 'clearing#level_select'
  get 'clearing/course_select', to: 'clearing#course_select', as: :clearing_course_select
  post 'clearing/course_select', to: 'clearing#course_select'
  get 'clearing/no_vacancies', to: 'clearing#no_vacancies', as: :clearing_no_vacancies
  post 'clearing/no_vacancies', to: 'clearing#no_vacancies'
  get 'clearing/grade_input', to: 'clearing#grade_input', as: :clearing_grade_input
  post 'clearing/grade_input', to: 'clearing#grade_input'
  get 'clearing/entry_requirements', to: 'clearing#entry_requirements', as: :clearing_entry_requirements
  post 'clearing/entry_requirements', to: 'clearing#entry_requirements'
  get 'clearing/outcome', to: 'clearing#outcome', as: :clearing_outcome
  post 'clearing/outcome', to: 'clearing#outcome'
  get 'clearing/result', to: 'clearing#result', as: :clearing_result
  post 'clearing/result', to: 'clearing#result'
  get 'clearing/ucas_lookup', to: 'clearing#ucas_lookup', as: :clearing_ucas_lookup
  post 'clearing/ucas_lookup', to: 'clearing#ucas_lookup'
  get 'clearing/offer_complete', to: 'clearing#offer_complete', as: :clearing_offer_complete
  post 'clearing/offer_complete', to: 'clearing#offer_complete'
  
  # Info/Exit pages
  get 'clearing/international_exit', to: 'clearing#international_exit', as: :clearing_international_exit
  post 'clearing/international_exit', to: 'clearing#international_exit'
  get 'clearing/withdrawal_info', to: 'clearing#withdrawal_info', as: :clearing_withdrawal_info
  post 'clearing/withdrawal_info', to: 'clearing#withdrawal_info'
  get 'clearing/change_course_info', to: 'clearing#change_course_info', as: :clearing_change_course_info
  post 'clearing/change_course_info', to: 'clearing#change_course_info'
  get 'clearing/accommodation_info', to: 'clearing#accommodation_info', as: :clearing_accommodation_info
  post 'clearing/accommodation_info', to: 'clearing#accommodation_info'
  get 'clearing/deferral_info', to: 'clearing#deferral_info', as: :clearing_deferral_info
  post 'clearing/deferral_info', to: 'clearing#deferral_info'
  get 'clearing/pg_exit', to: 'clearing#pg_exit', as: :clearing_pg_exit
  post 'clearing/pg_exit', to: 'clearing#pg_exit'
  get 'clearing/pharmacy_exit', to: 'clearing#pharmacy_exit', as: :clearing_pharmacy_exit
  post 'clearing/pharmacy_exit', to: 'clearing#pharmacy_exit'
  get 'clearing/medicine_exit', to: 'clearing#medicine_exit', as: :clearing_medicine_exit
  post 'clearing/medicine_exit', to: 'clearing#medicine_exit'
  get 'clearing/top_up_info', to: 'clearing#top_up_info', as: :clearing_top_up_info
  post 'clearing/top_up_info', to: 'clearing#top_up_info'
  
  # Status check
  post 'status_check', to: 'status_check#lookup', as: :status_check_lookup
  get 'status_check/verification', to: 'status_check#verification', as: :status_check_verification
  post 'status_check/verification', to: 'status_check#verification'
  get 'status_check/email_verification', to: 'status_check#email_verification', as: :status_check_email_verification
  post 'status_check/email_verification', to: 'status_check#email_verification'
  get 'status_check/result', to: 'status_check#result', as: :status_check_result
  get 'status_check/admissions_support', to: 'status_check#admissions_support', as: :status_check_admissions_support
  resources :status_check, only: [:index, :show]
  
  # Courses
  resources :courses, only: [:index, :show]
  
  # API endpoints
  namespace :api do
    resources :decisions, only: [:create]
    resources :enquiries, only: [:create]
  end
end
