class ChatController < ApplicationController
  layout false
  protect_from_forgery with: :null_session, only: [:create]

  def index
  end

  def create
    user_message = params[:message].to_s.strip
    return render json: { error: "Message is required" }, status: :unprocessable_entity if user_message.blank?

    render json: { response: ChatAgent.new.run(user_message) }
  rescue => e
    render json: { error: "Error: #{e.message}" }, status: :internal_server_error
  end
end
