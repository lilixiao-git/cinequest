class WatchlistItemsController < ApplicationController
  before_action :set_watchlist_item, only: [:show, :edit, :update, :destroy]

  def index
    @watchlist_items = WatchlistItem.all
  end

  def show

  end

  def new
    @watchlist_item = WatchlistItem.new
  end

  def create
    @watchlist_item = WatchlistItem.new(watchlist_item_params)
    if @watchlist_item.save
      redirect_to watchlist_items_path, notice: 'Watchlist item was successfully created.'
    else
      render :new
    end
  end

  def edit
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
