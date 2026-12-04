class SynchronizationSeedProvisioner
  SYNCHRONIZATIONS = [
    {
      version: "seed-success-v1",
      status: "success",
      created_count: 3,
      updated_count: 1,
      deactivated_count: 0,
      rejected_count: 1,
      rejections: [
        { id: "seed-invalid-001", reasons: ["La enumeración no coincide con la respuesta."] }
      ]
    },
    {
      version: "seed-unchanged-v1",
      status: "unchanged"
    },
    {
      version: "seed-failed-v1",
      status: "failed",
      error_message: "Error de ejemplo: no se pudo consultar la fuente."
    }
  ].freeze

  def self.call
    admin = User.find_by(role: "admin")

    SYNCHRONIZATIONS.each do |attributes|
      synchronization = Synchronization.find_or_initialize_by(version: attributes.fetch(:version))
      synchronization.assign_attributes(attributes.merge(user: admin))
      synchronization.save!
    end
  end
end
