# frozen_string_literal: true

class AddExpiresAtToSessions < ActiveRecord::Migration[8.1]
  def up
    add_column :sessions, :expires_at, :datetime

    say_with_time "Backfill sessions.expires_at" do
      Session.reset_column_information
      Session.find_each do |session|
        session.update_columns(expires_at: session.created_at + 30.days)
      end
    end

    change_column_null :sessions, :expires_at, false
  end

  def down
    remove_column :sessions, :expires_at
  end
end
