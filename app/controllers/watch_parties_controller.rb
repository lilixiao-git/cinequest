class WatchPartiesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_watch_party, only: %i[show edit update destroy]
  before_action :correct_user, only: %i[edit update destroy]

  def index
    @watch_parties = WatchParty.includes(:content).all
    @watch_parties.each do |watch_party|
      watch_party.backdrop_url = fetch_backdrops(watch_party.content.tmdb_id) if watch_party.content
    end
  end

  def new
    @watch_party = WatchParty.new
    @watch_party.content_id = params[:content_id] if params[:content_id].present?
  end

  def create
    @watch_party = WatchParty.new(watch_party_params)
    @watch_party.user = current_user # Assign the logged-in user

    if @watch_party.save
      redirect_to watch_party_path(@watch_party.id), notice: "Watch party created successfully!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @watch_party = WatchParty.includes(:participants).find(params[:id])
    puts "Participants: #{@watch_party.participants.inspect}"

    @messages = @watch_party.messages.includes(:user)
    @video_source = find_video_source(@watch_party.content)
    unless @watch_party.participants.include?(current_user)
      @watch_party.add_participant(current_user)
    end
  end

  def find_video_source(content)
    movie_id = content.tmdb_id.to_i
    puts "movie_id: #{movie_id}, type: #{movie_id.class}"

    # Fetch videos from TMDb
    begin
      videos_response = Tmdb::Movie.videos(movie_id)
      puts "videos_response: #{videos_response.inspect}"  # Log the response for debugging
    rescue Tmdb::Error => e
      puts "Error fetching videos: #{e.message}"  # Log the error message
      return "path_to_default_video.mp4"  # Fallback to default video on error
    end

    # Check if videos_response is an array
    if videos_response.is_a?(Array)
      # Filter out videos that are from YouTube
      youtube_videos = videos_response.select { |video| video.site == "YouTube" }

      # Select a random video and get its "key"
      video_key = youtube_videos.sample&.key

      if video_key
        # Use the YouTube embed URL format with autoplay
        "https://www.youtube.com/embed/#{video_key}?autoplay=1"
      else
        "path_to_default_video.mp4"
      end
    else
      puts "Invalid video response structure."
      "path_to_default_video.mp4"
    end
  end

  def edit
  end

  def update
    if @watch_party.update(watch_party_params)
      redirect_to @watch_party, notice: "Watch party was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @watch_party.destroy
    redirect_to watch_parties_path, notice: "Watch party was successfully deleted."
  end

  # Sync video playback (play, pause, seek)
  def sync
    @watch_party.update(sync_params)
    # Broadcast the updated sync to all users in the room
    ActionCable.server.broadcast "watch_party_#{@watch_party.id}", sync_data(@watch_party)
    head :ok
  end

def chat
  @message = @watch_party.messages.build(message_params)
  @message.user = current_user
  if @message.save
    # Broadcast the new message to all connected clients
    ActionCable.server.broadcast "watch_party_#{@watch_party.id}", {
      user_avatar: @message.user.avatar.present? ? @message.user.avatar.url : "default_avatar.png",
      user_name: @message.user.username,
      timestamp: @message.created_at.strftime("%Y-%m-%d %H:%M:%S"), # Adjust timestamp format as needed
      body: @message.body
    }
    # Respond with JSON to avoid a page refresh
    render json: {
      user_avatar: @message.user.avatar.present? ? @message.user.avatar.url : "default_avatar.png",
      user_name: @message.user.username,
      timestamp: @message.created_at.strftime("%Y-%m-%d %H:%M:%S"), # Adjust timestamp format as needed
      body: @message.body
    }, status: :created
  else
    render json: { errors: @message.errors.full_messages }, status: :unprocessable_entity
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


  def fetch_backdrops(tmdb_id)
    backdrops = Tmdb::Movie.backdrops(tmdb_id)
    if backdrops.any?
      backdrop_size = "original"
      "#{Tmdb::Configuration.get.images.secure_base_url}#{backdrop_size}#{backdrops.sample.file_path}"
    else
      nil
    end
  end


  def set_watch_party
    puts "Trying to find WatchParty with ID: #{params[:id]}"
    @watch_party = WatchParty.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    puts "WatchParty not found for ID: #{params[:id]}"
    redirect_to watch_parties_path, alert: "Watch party not found."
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

  def correct_user
    unless current_user == @watch_party.user
      redirect_to watch_parties_path, notice: "Not authorized to edit or delete this watch party"
    end
  end
end
