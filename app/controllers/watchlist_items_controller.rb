class WatchlistItemsController < ApplicationController
  before_action :set_watchlist_item, only: [:show, :edit, :update, :destroy]

  def index
    @watchlist_items = current_user.watchlist_items.includes(:content)
  end

  def show

  end


  def new
    @watchlist_item = WatchlistItem.new
  end

  def create
    Rails.logger.info("Params: #{params.inspect}")

    # Find the content by id if it already exists in the database
    @content = Content.find_by(id: watchlist_item_params[:content_id])

    unless @content
      # Content not found, fetch from TMDB API
      tmdb_service = TmdbService.new
      begin
        tmdb_movie = tmdb_service.fetch_movie_by_id(watchlist_item_params[:content_id])

        if tmdb_movie
          # Fetch movie details from the TMDB API
          director = tmdb_service.fetch_director(tmdb_movie.id)
          actors = tmdb_service.fetch_top_actors(tmdb_movie.id)

          # Create a new content record
          @content = Content.new(
            title: tmdb_movie.title,
            release_year: tmdb_movie.release_date[0..3],
            description: tmdb_movie.overview,
            director: director,
            actors: actors.join(', '),
            poster_path: tmdb_movie.poster_path,
            tmdb_rating: tmdb_movie.vote_average,
            content_type: "movie"
          )

          # Add genres to content
          tmdb_movie.genres.each do |genre|
            genre_record = Genre.find_or_create_by(name: genre.name)
            @content.genres << genre_record
          end

          # Save the content to the database
          if @content.save
            Rails.logger.info("New content saved: #{@content.inspect}")
          else
            Rails.logger.error("Failed to save content: #{@content.errors.full_messages}")
            redirect_back fallback_location: root_path, alert: 'Failed to save content.' and return
          end
        else
          flash[:alert] = "Movie not found."
          redirect_back fallback_location: root_path and return
        end
      rescue Tmdb::Error => e
        Rails.logger.error("TMDB API Error: #{e.message}")
        flash[:alert] = "Failed to retrieve movie from TMDB."
        redirect_back fallback_location: root_path and return
      end
    end

    # Now that the content is saved, add it to the user's watchlist
    @watchlist_item = WatchlistItem.new(
      user: current_user,
      content: @content, # Use the saved content
      status: 'pending' # Adjust the status as needed
    )

    if @watchlist_item.save
      redirect_to watchlist_items_path, notice: 'Content successfully added to watchlist.'
    else
      Rails.logger.error(@watchlist_item.errors.full_messages)
      redirect_back fallback_location: root_path, alert: 'Failed to add to watchlist.'
    end
  end

  def update
    if @watchlist_item.update(watchlist_item_params)
      redirect_to @watchlist_item, notice: 'Watchlist item was successfully updated.'
    else
      render :edit
    end
  end

  def destroy
    content = @watchlist_item.content  # Keep reference to the associated content

    @watchlist_item.destroy  # Remove the watchlist item

    # Check if any other watchlist items reference the same content
    if content.watchlist_items.empty?
      content.destroy  # Only destroy the content if it's no longer associated with any watchlist items
      Rails.logger.info("Content '#{content.title}' deleted as it was no longer referenced in any watchlists.")
    end

    redirect_to watchlist_items_url, notice: 'Watchlist item was successfully removed.'
  end

  private

  def set_watchlist_item
    @watchlist_item = WatchlistItem.find(params[:id])
  end

  def watchlist_item_params
    params.require(:watchlist_item).permit(:user_id, :content_id, :status, :rating)
  end
end
