class AddAnsweredToGuesses < ActiveRecord::Migration[8.1]
  def change
    add_column :guesses, :answered, :boolean, default: false, null: false
  end
end
