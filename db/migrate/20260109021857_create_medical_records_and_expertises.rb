# db/migrate/20240101000008_create_medical_records_and_expertises.rb
class CreateMedicalRecordsAndExpertises < ActiveRecord::Migration[8.1]
  def change
    # Histórico Médico
    create_table :medical_records do |t|
      t.references :pet, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true # O profissional que realizou o registro
      t.string :title, null: false
      t.text :description
      t.integer :category, default: 0 # 0: consulta, 1: vacina, 2: cirurgia, 3: exame
      t.datetime :date, null: false
      t.timestamps
    end

  end
end