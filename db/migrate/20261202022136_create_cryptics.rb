class CreateCryptics < ActiveRecord::Migration[8.1]
  def change
    create_table :cryptics do |t|
      t.string :external_id, null: false
      t.text :enunciado, null: false
      t.string :enumeracion, null: false
      t.string :respuesta, null: false
      t.json :definiciones, null: false, default: []
      t.json :indicadores, null: false, default: []
      t.json :material, null: false, default: []
      t.string :tipo, null: false
      t.string :dificultad, null: false
      t.text :ayuda
      t.text :explicacion
      t.string :autor
      t.boolean :activo, null: false, default: true

      t.timestamps
    end

    add_index :cryptics, :external_id, unique: true
    add_check_constraint :cryptics,
      "tipo IN ('anagrama', 'oculta', 'charada', 'contenedor', 'inversion', 'supresion', 'homofono', 'doble_definicion', 'iniciales', 'finales', 'sustitucion', 'simbolos', 'combinada')",
      name: "cryptics_tipo_valid"
    add_check_constraint :cryptics,
      "dificultad IN ('facil', 'medio', 'avanzado')",
      name: "cryptics_dificultad_valid"
  end
end
