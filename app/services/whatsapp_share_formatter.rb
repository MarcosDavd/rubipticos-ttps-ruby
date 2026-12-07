# app/services/whatsapp_share_formatter.rb
class WhatsappShareFormatter
  STATUS_LABELS = {
    "won" => "Resuelto",
    "lost" => "Sin intentos",
    "surrendered" => "Rendida"
  }.freeze

  def self.format(game)
    return "" unless game

    status_text = STATUS_LABELS.fetch(game.status.to_s, "En curso")
    difficulty_name = game.cryptic&.difficulty&.name || game.cryptic&.difficulty&.code.to_s.capitalize
    elapsed = game.elapsed_seconds
    daily_tag = game.daily? ? " (Diario x2)" : ""

    # Nunca incluye la respuesta del críptico
    [
      "Rubípticos (#{difficulty_name}#{daily_tag}) - #{status_text}",
      "Tiempo: #{elapsed}s | Intentos: #{game.attempts_count}/5 | Pistas: #{game.hints_used}/4",
      "Puntos: #{game.points}"                                                           # "Puntos: #{score}"
    ].join("\n")
  end
end
