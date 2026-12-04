# app/services/whatsapp_share_formatter.rb
class WhatsappShareFormatter
  STATUS_LABELS = {
    "won" => "Resuelto",
    "lost" => "Sin intentos",
    "surrendered" => "Rendida"
  }.freeze

  def self.format(game)
    return "" unless game

    status_text = STATUS_LABELS.fetch(game.try(:status).to_s, "En curso")
    difficulty_text = game.try(:difficulty).to_s.capitalize
    elapsed = game.respond_to?(:elapsed_seconds) ? game.elapsed_seconds : 0
    attempts = game.try(:attempts_count).to_i
    hints = game.try(:hints_used).to_i
    score = game.try(:score).to_i

    # Nunca incluye la respuesta del críptico
    [
      "Rubípticos (#{difficulty_text}) - #{status_text}",
      "Tiempo: #{elapsed}s | Intentos: #{attempts}/5 | Pistas: #{hints}/4",
      "Puntos: #{score}"
    ].join("\n")
  end
end
