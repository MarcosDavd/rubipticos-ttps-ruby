class Setting < ApplicationRecord
  validates :source_url, presence: true,
                         format: { with: URI::DEFAULT_PARSER.make_regexp(%w[http https]) }

  def self.current
    #Catálogo completo
    first_or_create!(source_url: "https://ecorrons.github.io/cryptics-api/v1/cryptics.json")

    #Versión
    # first_or_create!(source_url: "https://ecorrons.github.io/cryptics-api/v1/version.json")
    
    # Cripticos con errores
    # first_or_create!(source_url: "https://ecorrons.github.io/cryptics-api/v1/cryptics_with_errors.json")
  end

  VERSION_URL = "https://ecorrons.github.io/cryptics-api/v1/version.json"
end
