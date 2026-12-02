namespace :admin do
  desc "Crea o habilita el administrador inicial"
  task create: :environment do
    admin = AdminUserProvisioner.call
    puts "Administrador listo: #{admin.email}"
  end
end