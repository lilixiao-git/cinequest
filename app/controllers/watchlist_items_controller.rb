class WatchlistItemsController < ApplicationController
  before_action :set_watchlist_item, only: [:show, :edit, :update, :destroy]

  def index
    @watchlist_items = current_user.watchlist_items.includes(:content)
  end

  def show
    @content = Content.find_by(id: params[:id])

    Rails.logger.info("Content loaded: #{@content.inspect}")

    if @content.nil?
      tmdb_service = TmdbService.new
      tmdb_movie = tmdb_service.fetch_movie_by_id(params[:id])

      if tmdb_movie
        director = tmdb_service.fetch_director(tmdb_movie.id)
        actors = tmdb_service.fetch_top_actors(tmdb_movie.id)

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

        tmdb_movie.genres.each do |genre|
          genre_record = Genre.find_or_create_by(name: genre.name)
          @content.genres << genre_record
        end

        if @content.save
          Rails.logger.info("New content saved: #{@content.inspect}")
        else
          Rails.logger.error("Failed to save content: #{@content.errors.full_messages}")
        end
      else
        flash[:alert] = "Content not found."
        redirect_to contents_path and return
      end
    end
  end


  def new
    @watchlist_item = WatchlistItem.new
  end

  def create
    @watchlist_item = WatchlistItem.new(watchlist_item_params)
    @watchlist_item.user_id = current_user.id
    @watchlist_item.status = 'pending'

    if @watchlist_item.save
      redirect_to watchlist_items_path, notice: 'Watchlist item was successfully created.'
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
    @watchlist_item.destroy
    redirect_to watchlist_items_url, notice: 'Watchlist item was successfully destroyed.'
  end

  private

  def set_watchlist_item
    @watchlist_item = WatchlistItem.find(params[:id])
  end

  def watchlist_item_params
    params.require(:watchlist_item).permit(:user_id, :content_id, :status, :rating)
  end
end
