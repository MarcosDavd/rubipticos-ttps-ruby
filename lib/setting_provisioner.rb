class SettingProvisioner
  def self.call
    Setting.current
  end
end
