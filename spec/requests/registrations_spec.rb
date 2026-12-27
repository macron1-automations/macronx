require "rails_helper"

RSpec.describe "User registrations", type: :request do
  describe "when signups are enabled" do
    around do |example|
      original = ENV["DISABLE_SIGNUPS"]
      ENV["DISABLE_SIGNUPS"] = nil
      example.run
    ensure
      ENV["DISABLE_SIGNUPS"] = original
    end

    it "renders the signup page" do
      get new_user_registration_path
      expect(response).to have_http_status(:ok)
    end

    it "shows the create account link on the login page" do
      get new_user_session_path
      expect(response.body).to include("Create an account")
    end

    it "creates a new user" do
      expect {
        post user_registration_path, params: {
          user: {
            email: "newuser@example.com",
            password: "password123",
            password_confirmation: "password123"
          }
        }
      }.to change(User, :count).by(1)
    end
  end

  describe "when DISABLE_SIGNUPS is false" do
    around do |example|
      original = ENV["DISABLE_SIGNUPS"]
      ENV["DISABLE_SIGNUPS"] = "false"
      example.run
    ensure
      ENV["DISABLE_SIGNUPS"] = original
    end

    it "keeps signups enabled" do
      get new_user_registration_path
      expect(response).to have_http_status(:ok)
    end
  end

  describe "when DISABLE_SIGNUPS is true" do
    around do |example|
      original = ENV["DISABLE_SIGNUPS"]
      ENV["DISABLE_SIGNUPS"] = "true"
      example.run
    ensure
      ENV["DISABLE_SIGNUPS"] = original
    end

    it "redirects GET /users/sign_up to login with an alert" do
      get new_user_registration_path
      expect(response).to redirect_to(new_user_session_path)
      expect(flash[:alert]).to eq("Signups are currently disabled.")
    end

    it "hides the create account link on the login page" do
      get new_user_session_path
      expect(response.body).not_to include("Create an account")
    end

    it "does not create a new user on POST /users" do
      expect {
        post user_registration_path, params: {
          user: {
            email: "blocked@example.com",
            password: "password123",
            password_confirmation: "password123"
          }
        }
      }.not_to change(User, :count)

      expect(response).to redirect_to(new_user_session_path)
      expect(flash[:alert]).to eq("Signups are currently disabled.")
    end
  end
end
