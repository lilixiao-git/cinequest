class CineChallengesController < ApplicationController
  def index
    @leaderboard = [
      { username: "CinemaBuff24", level: 15, avatar: "avatars/avatar1.jpg", badges: [{ name: "Sci-Fi Master", image_url: "badges/1.png" }, { name: "Drama King", image_url: "badges/2.png" }] },
      { username: "ActionFanatic", level: 12, avatar: "avatars/avatar2.jpg", badges: [{ name: "Action Pro", image_url: "badges/3.png" }] },
      { username: "ClassicFilmLover", level: 14, avatar: "avatars/avatar3.jpg", badges: [{ name: "Golden Age", image_url: "badges/4.png" }, { name: "Director's Cut", image_url: "badges/5.png" }] },
      { username: "IndieFilmGuru", level: 10, avatar: "avatars/avatar4.jpg", badges: [{ name: "Indie Enthusiast", image_url: "badges/6.png" }] },
      { username: "HorrorJunkie", level: 13, avatar: "avatars/avatar5.jpg", badges: [{ name: "Horror Buff", image_url: "badges/7.png" }] },
      { username: "FantasyFan24", level: 11, avatar: "avatars/avatar6.jpg", badges: [{ name: "Fantasy Expert", image_url: "badges/8.png" }] },
      { username: "DocumentaryDiva", level: 9, avatar: "avatars/avatar7.jpg", badges: [{ name: "Documentary Buff", image_url: "badges/9.png" }] },
      { username: "RomComQueen", level: 8, avatar: "avatars/avatar8.jpg", badges: [{ name: "Rom-Com Aficionado", image_url: "badges/2.png" }] },
      { username: "ThrillerSeeker", level: 13, avatar: "avatars/avatar9.jpg", badges: [{ name: "Thriller Enthusiast", image_url: "badges/3.png" }] }
    ]

    if user_signed_in?
      current_user_data = {
        username: current_user.username, # Assuming `current_user.username` is available
        level: 10,  # You can replace this with actual level data from your app
        avatar: current_user.avatar.present? ? url_for(current_user.avatar) : "default_avatar.png",  # Using default avatar if none is attached
        badges: [
          { name: "Movie Buff", image_url: "badges/1.png" },
          { name: "CineMaster", image_url: "badges/3.png" }
        ] # Customize these badges as you need
      }

      # Add the current user to the leaderboard
      @leaderboard.unshift(current_user_data)
    end

    # Optionally shuffle the leaderboard so the current user isn't always on top
    @leaderboard.shuffle!
  end
end
