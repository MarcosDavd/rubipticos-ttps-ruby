class StreakUpdater
  def self.call(player, today: Date.current)
    new(player, today).call
  end
  def initialize(player, today)
    @player=player
    @today=today
  end
  def call
    # primero me fijo si ya jugo hoy
    return if played_today?
    current= continues_streak? ? @player.current_streak + 1 : 1
    @player.update!(
        current_streak: current,
        best_streak: [ @player.best_streak, current ].max,
        last_played_on: @today
    )
  end

  private
  # regunta si ya jugo hoy
  def played_today?
    @player.last_played_on == @today
  end
  # pregunta si lleva bien la racha, es deir si jugo ayer
  def continues_streak?
    @player.last_played_on == @today.yesterday
  end
end
