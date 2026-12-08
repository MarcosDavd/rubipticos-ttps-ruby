class ScoreCalculator
  MIN_POINTS=10
  MIN_TIME_FACTOR=0.25
  HINT_PENALTY=0.2
  STREAK_BONUS=0.05
  MAX_STREAK_FACTOR=1.5

  def self.call(game)
    new(game).call
  end

  def initialize(game)
    @game=game
    @cryptic=game.cryptic
    @player=game.player
  end

  def call
    points = base * time_factor * hints_factor * streak_factor
    points = [ points.round, MIN_POINTS ].max
    @game.daily? ? points * 2 : points
  end

  private

  def base
    @cryptic.cryptic_type.points * @cryptic.difficulty.multiplier
  end
  def time_factor
    reference = @cryptic.difficulty.reference_seconds
    seconds = @game.duration_seconds
    return 1 if seconds <= reference
    # retorno lo correspondiete o el minimo
    [ reference.to_f / seconds, MIN_TIME_FACTOR ].max
  end
  def hints_factor
    1- HINT_PENALTY * @game.hints_used
  end
  def streak_factor
    [ 1+ STREAK_BONUS * @player.current_streak, MAX_STREAK_FACTOR ].min
  end
end
