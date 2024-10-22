class WatchPartiesController < ApplicationController
  before_action :set_watch_party, only: [:show, :sync, :chat]

  def index
    @watch_parties = WatchParty.all
  end

  def new
    @watch_party = WatchParty.new
  end

  def create
    @watch_party = WatchParty.new(watch_party_params)
    @watch_party.user = current_user # Assign the logged-in user

    if @watch_party.save
      redirect_to watch_party_path(@watch_party), notice: "Watch party created successfully!"
    else
      render :new, status: :unprocessable_entity
    end
  end


  def show
    @messages = @watch_party.messages.includes(:user)
    #Display the watch party room
  end

  # Sync video playback (play, pause, seek)
  def sync
    @watch_party.update(sync_params)
    # Broadcast the updated sync to all users in the room
    ActionCable.server.broadcast "watch_party_#{@watch_party.id}", sync_data(@watch_party)
    head :ok
  end

  # Handle chat messages
  def chat
    @message = @watch_party.messages.build(message_params)
    @message.user = current_user
    if @message.save
      redirect_to watch_party_path(@watch_party), notice: "Message sent!"
    else
      @messages = @watch_party.messages.includes(:user)
      render :show, status: :unprocessable_entity
    end
  end


  # Assuming the user is joining the watch party
  def join
    @watch_party = WatchParty.find(params[:id])
    unless @watch_party.participants.include?(current_user)
      @watch_party.participants << current_user
    end
    redirect_to @watch_party, notice: "You've successfully joined the Watch Party!"
  end


  private

  def watch_party_params
    params.require(:watch_party).permit(:name, :description, :date, :content_id)
  end

  def set_watch_party
    @watch_party = WatchParty.find(params[:id])
  end

  def sync_params
    params.permit(:current_video_time, :is_playing)
  end

  def sync_data(watch_party)
    {
      current_time: watch_party.current_video_time,
      is_playing: watch_party.is_playing
    }
  end

  def message_params
    params.require(:message).permit(:body)
  end

end
