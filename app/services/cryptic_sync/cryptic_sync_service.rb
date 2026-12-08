require "net/http"
require "json"
require "uri"

module CrypticSync
  class CrypticSyncService
    TIMEOUT = 10
    VERSION_URL = "https://ecorrons.github.io/cryptics-api/v1/version.json"

    def initialize(user: nil, source_url: nil)
      @user = user
      @source_url = source_url || Setting.current.source_url
    end

    def call
      payload = fetch_data(@source_url)
      remote_version = payload.fetch("version")

      # Valida si la versión es la vigente
      unless validate_version?(remote_version)
        raise "La versión del catálogo configurado esta desactualizada."
      end

      # Valida si la version remota es la misma que la última sincronización.
      if unchanged_version?(remote_version)
        Cryptic.where(active: true).update_all(daily_eligible: true)
        return Synchronization.create!(user: @user, version: remote_version, status: "unchanged")
      end

      items = extract_items(payload)

      stats = process_items(items)
      raise "El catálogo no contiene crípticos válidos." if stats[:seen_source_ids].empty?

      deactivated = deactivate_missing(stats[:received_source_ids])

      Synchronization.create!(
        user: @user,
        version: remote_version,
        status: "success",
        created_count: stats[:created],
        updated_count: stats[:updated],
        deactivated_count: deactivated,
        rejected_count: stats[:rejected].size,
        rejections: stats[:rejected]
      )
    rescue StandardError => e
      Synchronization.create!(
        user: @user,
        version: remote_version,
        status: "failed",
        error_message: "#{e.message}"
      )
    end

    private

    def extract_items(payload)
      return payload if payload.is_a?(Array)
      return payload["cripticos"] if payload.is_a?(Hash) && payload["cripticos"].is_a?(Array)

      raise "Formato JSON inesperado en el catálogo"
    end

    def validate_version?(remote_version)
      payload = fetch_data(VERSION_URL)
      local_version = payload["version"]

      return false if local_version.blank?

      local_version == remote_version
    end

    def unchanged_version?(remote_version)
      return false if remote_version.blank?

      last_success = Synchronization.where(status: "success").order(created_at: :desc).first
      last_success.present? && last_success.version == remote_version
    end

    def process_items(items)
      created = 0
      updated = 0
      rejected = []
      seen_source_ids = []
      received_source_ids = []

      items.each_with_index do |raw, idx|
        unless raw.is_a?(Hash)
          rejected << { id: "item-#{idx}", reasons: [ "Elemento JSON inválido" ] }
          next
        end

        source_id = raw["id"].to_s.strip
        if source_id.present? && received_source_ids.include?(source_id)
          rejected << { id: source_id, reasons: [ "ID duplicado en el catálogo" ] }
          next
        end
        received_source_ids << source_id if source_id.present?

        # Si no existe el criptico nuevo lo crea
        # Cuando lo crea saltan las validaciones de cryptic.
        cryptic = Cryptic.find_by(source_id: source_id) || Cryptic.new(source_id: source_id)
        was_persisted = cryptic.persisted?

        assign_attributes_from_api(cryptic, raw)

        if cryptic.valid?
          cryptic.active = true
          cryptic.save!
          seen_source_ids << source_id
          was_persisted ? updated += 1 : created += 1
        else
          rejected << {
            id: source_id.presence || "sin-id-#{idx}",
            reasons: cryptic.errors.full_messages
          }
        end
      end

      {
        created: created,
        updated: updated,
        rejected: rejected,
        seen_source_ids: seen_source_ids,
        received_source_ids: received_source_ids
      }
    end

    def assign_attributes_from_api(cryptic, raw)
      cryptic_type = CrypticType.find_by(code: raw["tipo"].to_s.strip.downcase)
      difficulty = Difficulty.find_by(code: raw["dificultad"].to_s.strip.downcase)

      cryptic.assign_attributes(
        clue: raw["enunciado"],
        enumeration: raw["enumeracion"],
        answer: raw["respuesta"],
        definitions: Array(raw["definiciones"]),
        indicators: Array(raw["indicadores"]),
        material: Array(raw["material"]),
        cryptic_type: cryptic_type,
        difficulty: difficulty,
        hint: raw["ayuda"],
        explanation: raw["explicacion"],
        author: raw["autor"],
        daily_eligible: true
      )
    end

    def deactivate_missing(seen_source_ids)
      scope = Cryptic.where(active: true)
      scope = scope.where.not(source_id: seen_source_ids) if seen_source_ids.any?
      scope.update_all(active: false, updated_at: Time.current)
    end

    def fetch_data(url_string)
      uri = URI.parse(url_string)
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = (uri.scheme == "https")
      http.open_timeout = TIMEOUT
      http.read_timeout = TIMEOUT

      request = Net::HTTP::Get.new(uri.request_uri)
      response = http.request(request)

      unless response.is_a?(Net::HTTPSuccess)
        raise "al consultar #{url_string}"
      end

      JSON.parse(response.body)
    end
  end
end
