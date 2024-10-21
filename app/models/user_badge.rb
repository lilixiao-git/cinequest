class UserBadge < ApplicationRecord
  belongs_to :user
  belongs_to :badge

  def self.check_and_award_badges(user, content)
    check_badges(user, content.actors, "actor")
    check_badges(user, content.directors, "director")
    check_badges(user, content.genres, "genre")
  end

  private

  def self.check_badges(user, items, badge_type)
    association_mapping = {
      "actor" => "actors_contents",
      "director" => "directors_contents",
      "genre" => "content_genres" # Ensure this matches your actual join table name
    }

    join_table = association_mapping[badge_type]

    items.each do |item|
      count = user.watched_contents.joins(content: join_table)
                  .where("#{join_table}.#{badge_type}_id = ?", item.id).count
      award_badge(user, badge_type, item.id, count)
    end
  end

  def self.award_badge(user, badge_type, reference_id, count)
    badge = find_badge(badge_type, reference_id, count)

    if badge
      puts "Attempting to award badge: #{badge.name} to #{user.email}"

      unless user.user_badges.exists?(badge: badge)
        user_badge = user.user_badges.build(badge: badge)

        if user_badge.save
          puts "Badge awarded successfully: #{badge.name} to #{user.email}"
        else
          puts "Failed to award badge: #{user_badge.errors.full_messages.join(', ')}"
        end
      else
        puts "User already has the badge: #{badge.name}"
      end
    else
      puts "No badge found for type: #{badge_type}, reference_id: #{reference_id}, count: #{count}"
    end
  end

  def self.find_badge(badge_type, reference_id, count)
    badge_name = case count
    when 1
                   "#{badge_type.capitalize} Bronze"
    when 5
                   "#{badge_type.capitalize} Silver"
    when 10
                   "#{badge_type.capitalize} Gold"
    else
                   nil
    end

    Badge.find_by(badge_type: badge_type, reference_id: reference_id, name: badge_name)
  end
end
