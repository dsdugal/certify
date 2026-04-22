# frozen_string_literal: true

class AddUserIdToCertificates < ActiveRecord::Migration[8.1]
  def up
    add_reference :certificates, :user, null: true, foreign_key: true

    say_with_time "Backfill certificates.user_id" do
      uid = User.order(:id).pick(:id)
      raise ActiveRecord::IrreversibleMigration, "At least one user is required to backfill certificates" unless uid

      Certificate.in_batches.update_all(user_id: uid)
    end

    change_column_null :certificates, :user_id, false
  end

  def down
    remove_reference :certificates, :user, foreign_key: true
  end
end
