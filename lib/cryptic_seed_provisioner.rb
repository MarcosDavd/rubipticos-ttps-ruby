class CrypticSeedProvisioner
  def self.call(sync_service: CrypticSync::CrypticSyncService.new)
    synchronization = sync_service.call
    if %w[success unchanged].include?(synchronization.status)
      raise "La sincronización no dejó crípticos activos para jugar." unless Cryptic.where(active: true).exists?

      return synchronization
    end

    raise "No se pudo sincronizar el catálogo para los seeds: #{synchronization.error_message}"
  end
end
