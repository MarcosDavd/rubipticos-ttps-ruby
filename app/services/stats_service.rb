module StatsService
    class StatsService
        def game_most_played_last_x_days(days)
            ago = days.days.ago..Time.current
            counts = Game.where(started_at: ago)
             .group(:cryptic_id)
             .count

            top_count = counts.values.max
            most_played = counts.select { |_cryptic_id, count| count == top_count }
                                .map { |id, count| [Cryptic.find(id).clue, count] }

            most_played
        end

        def percentage_of_cryptics_solved_by_user(user_id)
            total_games = Game.where(player_id: user_id).count
            solved_games = Game.where(player_id: user_id, status: 'completed').count

            return 0 if total_games.zero?

            (solved_games.to_f / total_games * 100).round(2)
        end
    end
end