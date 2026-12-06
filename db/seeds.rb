AdminUserProvisioner.call
CrypticTypeProvisioner.call
DifficultyProvisioner.call
SettingProvisioner.call

if Rails.env.development?
  # CrypticSeedProvisioner.call
  # SynchronizationSeedProvisioner.call
  StatsDemoSeedProvisioner.call
end

