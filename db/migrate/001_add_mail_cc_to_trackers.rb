# frozen_string_literal: true

class AddMailCcToTrackers < ActiveRecord::Migration[7.1]
  def up
    add_column :trackers, :mail_cc, :string, default: '', null: false
  end

  def down
    remove_column :trackers, :mail_cc
  end
end
