class CreateAuthenticate < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :email,           null: false
      t.string :password_digest, null: false
      t.integer :role,           null: false, default: 1 # 0: admin, 1: employee, 2: customer
      t.boolean :verified,       null: false, default: false
      t.boolean :active,       null: false, default: true
      t.string :function,     null: false, default: 3  # admin: 0, staff: 1, veterinario: 2, customer: 3
      t.datetime :last_login_at
      t.timestamps
    end
    add_index :users, :email, unique: true

    create_table :sessions do |t|
      t.references :user, null: false, foreign_key: true
      t.string :ip_address
      t.string :user_agent
      t.timestamps
    end
  end
end