AdminUserProvisioner.call
CrypticTypeProvisioner.call
DifficultyProvisioner.call
SettingProvisioner.call
CrypticSeedProvisioner.call

if Rails.env.development?
  # SynchronizationSeedProvisioner.call
  # StatsDemoSeedProvisioner.call
  # LeaderboardDemoSeedProvisioner.call
end
