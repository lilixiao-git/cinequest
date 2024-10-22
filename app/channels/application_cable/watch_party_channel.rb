module ApplicationCable
  class WatchPartyChannel < Channel
    def subscribed
      watch_party = WatchParty.find(params[:watch_party_id])
      stream_for watch_party
    end

    def unsubscribed
      # Any cleanup needed when channel is unsubscribed
    end
  end
end
