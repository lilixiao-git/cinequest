class WatchlistItemsController < ApplicationController
  def index
    @watchlist_items = current_user.watchlist_items.includes(content: [ :actors, :directors ])
    @genres = Genre.where(name: [
      "Action", "Animation", "Science Fiction", "Comedy", "Drama",
      "Documentary", "Adventure", "Fantasy", "Horror"
    ])

@directors = Director.joins(:directors_contents)
                     .joins(:contents)
                     .where("contents.tmdb_rating > ? AND contents.tmdb_rating < ?", 7.9, 9.5)
                     .group("directors.id")
                     .having("COUNT(contents.id) >= ?", 3)
                     .order("RANDOM()")
                     .limit(10)


@actors = Actor.joins(:actors_contents)
               .joins(:contents)
               .where("contents.tmdb_rating > ? AND contents.tmdb_rating < ?", 8.0, 9.5)
               .group("actors.id")
               .order("RANDOM()")
               .limit(10)
  end




  def show
  end


  def new
    @watchlist_item = WatchlistItem.new
  end

  def create
    Rails.logger.info("Params: #{params.inspect}")

    @content = Content.find_by(id: watchlist_item_params[:content_id])
    existing_item = current_user.watchlist_items.find_by(content: @content)

    if existing_item
      existing_item.destroy

      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace("icon-#{@content.id}",
            inline: "<i class='fa-regular fa-bookmark' id='icon-#{@content.id}'></i>"
          )
        end
        format.html { redirect_to watchlist_items_path, notice: "Watchlist item removed." }
      end
      return
    end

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
      Rails.logger.info("Watchlist item created: #{@watchlist_item.inspect}")
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to watchlist_items_path, notice: "Content successfully added to watchlist." }
      end
    else
      Rails.logger.error("Failed to create watchlist item: #{@watchlist_item.errors.full_messages.join(', ')}")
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
    existing_item = WatchlistItem.find(params[:id])
    @content = existing_item.content

    existing_item.destroy

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.remove("watchlist-item-#{existing_item.id}")
      end
      format.html { redirect_to watchlist_items_url, notice: "Watchlist item was successfully removed." }
    end
  end






  private

  def set_watchlist_item
    @watchlist_item = WatchlistItem.find(params[:id])
  end

  def watchlist_item_params
    params.require(:watchlist_item).permit(:user_id, :content_id, :status, :rating)
  end
end
