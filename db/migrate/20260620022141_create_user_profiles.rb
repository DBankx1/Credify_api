class CreateUserProfiles < ActiveRecord::Migration[8.0]
  def change
    create_table :user_profiles do |t|
      t.string :first_name, null: false
      t.string :middle_name
      t.string :last_name, null: false
      t.string :email, null: false
      t.integer :user_type, null: false, default: 0
      t.string :phone
      t.string :country
      t.string :linkedin_url
      t.string :auth0_user_id, null: false
      t.boolean :email_verified, null: false, default: false

      t.timestamps
    end

    add_index :user_profiles, :email, unique: true
    add_index :user_profiles, :auth0_user_id, unique: true
    add_index :user_profiles, :user_type
  end
end
