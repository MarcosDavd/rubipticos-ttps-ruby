class DailyCrypticSelector
  # Selecciona de forma determinística un críptico elegible para el día a partir de la fecha
  # 
  def self.select_for(cryptics = Cryptic.all, date: Date.current)
    scope = cryptics.respond_to?(:where) ? cryptics : Cryptic.where(id: Array(cryptics).map(&:id))
    scope = scope.where(active: true) if scope.column_names.include?("active")
    scope = scope.where(daily_eligible: true) if scope.column_names.include?("daily_eligible")

    ordered = scope.order(:id).to_a
    return nil if ordered.empty?

    # Mismo índice para todos los jugadores en una misma fecha ISO
    day_seed = date.strftime("%Y-%m-%d").sum
    ordered[day_seed % ordered.length]
  end
end
