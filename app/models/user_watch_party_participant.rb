class UserWatchPartyParticipant < ApplicationRecord
  belongs_to :user
  belongs_to :watch_party
end
