class WatchlistItemsController < ApplicationController
  before_action :set_watchlist_item, only: [ :show, :edit, :update, :destroy ]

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

    @content = Content.find_by(id: watchlist_item_params[:content_id])

    unless @content
      tmdb_service = TmdbService.new
      begin
        tmdb_movie = tmdb_service.fetch_movie_by_id(watchlist_item_params[:content_id])

        if tmdb_movie
          director = tmdb_service.fetch_director(tmdb_movie.id)
          actors = tmdb_service.fetch_top_actors(tmdb_movie.id)

          @content = Content.new(
            tmdb_id: tmdb_movie.id,
            title: tmdb_movie.title,
            release_year: tmdb_movie.release_date[0..3],
            description: tmdb_movie.overview,
            director: director,
            actors: actors.join(", "),
            poster_path: tmdb_movie.poster_path,
            tmdb_rating: tmdb_movie.vote_average,
            content_type: "movie"
          )

          tmdb_movie.genres.each do |genre|
            genre_record = Genre.find_or_create_by(name: genre.name)
            @content.genres << genre_record
          end

          if @content.save
            Rails.logger.info("New content saved: #{@content.inspect}")
          else
            Rails.logger.error("Failed to save content: #{@content.errors.full_messages}")
            redirect_back fallback_location: root_path, alert: "Failed to save content." and return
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

    @watchlist_item = WatchlistItem.new(
      user: current_user,
      content: @content,
      status: "pending"
    )

    if @watchlist_item.save
      Rails.logger.info("Watchlist item created: #{@watchlist_item.inspect}") # Add this line
      respond_to do |format|
        format.turbo_stream   # This will look for create.turbo_stream.erb
        format.html { redirect_to watchlist_items_path, notice: "Content successfully added to watchlist." }
      end
    else
      Rails.logger.error("Failed to create watchlist item: #{@watchlist_item.errors.full_messages.join(', ')}") # Add this line
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.append("watchlist-items", partial: "watchlist_items/item", locals: { watchlist_item: @watchlist_item }) }
        format.html { redirect_back fallback_location: root_path, alert: "Failed to add to watchlist." }
      end
    end
  end

  def update
    if @watchlist_item.update(watchlist_item_params)
      redirect_to @watchlist_item, notice: "Watchlist item was successfully updated."
    else
      render :edit
    end
  end

  def destroy
    content = @watchlist_item.content

    @watchlist_item.destroy

    Rails.logger.info("Watchlist item for content '#{content.title}' removed from user's watchlist.")

    redirect_to watchlist_items_url, notice: "Watchlist item was successfully removed."
  end

  private

  def set_watchlist_item
    @watchlist_item = WatchlistItem.find(params[:id])
  end

  def watchlist_item_params
    params.require(:watchlist_item).permit(:user_id, :content_id, :status, :rating)
  end
end
