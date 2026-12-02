class DailyCrypticSelector
  # Espera una relación de ActiveRecord o un array de objetos «cryptic» activos, ordenados de manera consistente.
  def self.select_for(cryptics, date: Date.current)
    ordered = cryptics.respond_to?(:order) ? cryptics.order(:id).to_a : Array(cryptics).sort_by { |c| c.id.to_s }
    return nil if ordered.empty?

    # Índice determinista derivado de una fecha ISO, de modo que todos los jugadores reciban el mismo acertijo diario.
    day_seed = date.strftime("%Y-%m-%d").sum
    ordered[day_seed % ordered.length]
  end
end
