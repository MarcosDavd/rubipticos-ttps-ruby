class DailyCrypticSelector
  SOLVED_STATUSES = %w[solved won].freeze

  # Selecciona de forma determinística para una fecha un críptico elegible
  # priorizando aquellos que todavía no hayan sido resuelto por ningún jugador
  def self.select_for(cryptics = Cryptic.all, date: Date.current)
    scope = cryptics.respond_to?(:where) ? cryptics : Cryptic.where(id: Array(cryptics).map(&:id))
    scope = scope.where(active: true) if scope.column_names.include?("active")
    scope = scope.where(daily_eligible: true) if scope.column_names.include?("daily_eligible")

    candidate_scope = scope
    if defined?(Game) && Game.table_exists?
      solved_ids = Game.where(status: SOLVED_STATUSES).distinct.pluck(:cryptic_id).compact
      unsolved_scope = solved_ids.any? ? scope.where.not(id: solved_ids) : scope

      # Si todavía hay crípticos sin resolver por nadie, usamos ese subconjunto;
      # si ya se resolvieron todos, usamos todos los elegibles como respaldo
      if unsolved_scope.exists?
        candidate_scope = unsolved_scope
      end
    end

    ordered = candidate_scope.order(:id).to_a
    return nil if ordered.empty?

    # Mismo cálculo para todos los jugadores en la misma fecha ISO
    day_seed = date.strftime("%Y-%m-%d").sum
    ordered[day_seed % ordered.length]
  end
end
