# frozen_string_literal: true

class CreateCertifySchema < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :email_address, null: false
      t.string :password_digest, null: false

      t.timestamps
    end
    add_index :users, :email_address, unique: true

    create_table :sessions do |t|
      t.references :user, null: false, foreign_key: true
      t.string :ip_address
      t.string :user_agent
      t.string :token

      t.timestamps
    end
    add_index :sessions, :token, unique: true

    create_table :certificates do |t|
      t.string :hostname, null: false
      t.string :issuer
      t.datetime :not_before, null: false
      t.datetime :not_after, null: false
      t.datetime :revoked_at

      t.timestamps
    end
    add_index :certificates, :revoked_at
  end
end
