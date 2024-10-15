class WatchPartiesController < ApplicationController
  before_action :set_watch_party, only: %i[show edit update destroy]

  def index
    @watch_parties = WatchParty.all
  end

  def show
  end

  def new
    @watch_party = WatchParty.new
  end

  def create
    @watch_party = WatchParty.new(watch_party_params)
    if @watch_party.save
      redirect_to @watch_party, notice: 'Watch party was successfully created.'
    else
      render :new
    end
  end

  def edit
  end

  def update
    if @watch_party.update(watch_party_params)
      redirect_to @watch_party, notice: 'Watch party was successfully updated.'
    else
      render :edit
    end
  end

  def destroy
    @watch_party.destroy
    redirect_to watch_parties_url, notice: 'Watch party was successfully destroyed.'
  end

  private

  def set_watch_party
    @watch_party = WatchParty.find(params[:id])
  end

  def watch_party_params
    params.require(:watch_party).permit(:content_id, :host_id, :scheduled_time)
  end
end
