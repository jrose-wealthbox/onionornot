class CreateGuesses < ActiveRecord::Migration[8.1]
  def change
    create_table :guesses do |t|
      t.references :game, null: false, foreign_key: true
      t.references :headline, null: false, foreign_key: true
      t.integer :position, null: false
      t.boolean :is_onion, null: false
      t.boolean :correct, null: false

      t.timestamps
    end

    add_index :guesses, [:game_id, :position], unique: true
  end
end
