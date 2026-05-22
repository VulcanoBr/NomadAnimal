class CreateServiceExpertises < ActiveRecord::Migration[8.1]
  def change
    # Tabela de ligação: Funcionário <-> Serviço (Especialidade)
    create_table :service_expertises do |t|
      t.references :user, null: false, foreign_key: true
      t.references :service, null: false, foreign_key: true
      t.timestamps
    end
  end
end
