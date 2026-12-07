# app/services/whatsapp_share_formatter.rb
class WhatsappShareFormatter
  STATUS_LABELS = {
    "won" => "Críptico resuelto",
    "lost" => "Intentos agotados",
    "surrendered" => "Me rendí"
  }.freeze

  def self.format(game, play_url: nil)
    return "" unless game

    status_text = STATUS_LABELS.fetch(game.status.to_s, "En curso")
    difficulty_name = game.cryptic&.difficulty&.name || game.cryptic&.difficulty&.code.to_s.capitalize
    minutes, seconds = game.elapsed_seconds.divmod(60)
    elapsed = minutes.positive? ? "#{minutes} min #{seconds} s" : "#{seconds} s"
    daily_tag = game.daily? ? " (Diario x2)" : ""

    message = [
      "*Rubípticos · #{difficulty_name}#{daily_tag}*",
      "#{status_text}",
      "Tiempo: #{elapsed}",
      "Intentos: #{game.attempts_count}/5 | Pistas: #{game.hints_used}/4",
      "Puntaje: #{game.points} puntos"
    ]
    message.concat([ "", "¿Te animás a jugar también?", play_url ]) if play_url.present?

    message.join("\n")
  end
end
