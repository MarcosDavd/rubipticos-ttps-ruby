class CreateCryptics < ActiveRecord::Migration[8.1]
  def change
    create_table :cryptics do |t|
      t.string :source_id, null: false
      t.text :clue, null: false
      t.string :enumeration, null: false
      t.string :answer, null: false
      t.json :definitions, null: false, default: []
      t.json :indicators, null: false, default: []
      t.json :material, null: false, default: []
      t.references :cryptic_type, null: false, foreign_key: true
      t.references :difficulty, null: false, foreign_key: true, index: false
      t.text :hint
      t.text :explanation
      t.string :author
      t.boolean :active, null: false, default: true
      t.boolean :daily_eligible, null: false, default: false

      t.timestamps
    end
    add_index :cryptics, :source_id, unique: true
    add_index :cryptics, [ :difficulty_id, :active ]
  end
end

# lo que habia hecho
# class CreateCryptics < ActiveRecord::Migration[8.1]
#   def change
#     create_table :cryptics do |t|
#       t.string :external_id, null: false
#       t.text :enunciado, null: false
#       t.string :enumeracion, null: false
#       t.string :respuesta, null: false
#       t.json :definiciones, null: false, default: []
#       t.json :indicadores, null: false, default: []
#       t.json :material, null: false, default: []
#       t.string :tipo, null: false
#       t.string :dificultad, null: false
#       t.text :ayuda
#       t.text :explicacion
#       t.string :autor
#       t.boolean :activo, null: false, default: true

#       t.timestamps
#     end

#     add_index :cryptics, :external_id, unique: true
#     add_check_constraint :cryptics,
#       "tipo IN ('anagrama', 'oculta', 'charada', 'contenedor', 'inversion', 'supresion', 'homofono', 'doble_definicion', 'iniciales', 'finales', 'sustitucion', 'simbolos', 'combinada')",
#       name: "cryptics_tipo_valid"
#     add_check_constraint :cryptics,
#       "dificultad IN ('facil', 'medio', 'avanzado')",
#       name: "cryptics_dificultad_valid"
#   end
# end

