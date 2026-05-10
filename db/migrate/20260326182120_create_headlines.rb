class CreateHeadlines < ActiveRecord::Migration[8.1]
  def change
    create_table :headlines do |t|
      t.string :title, null: false
      t.string :source, null: false
      t.string :source_url, null: false
      t.text :summary
      t.datetime :published_at
      t.integer :times_shown, default: 0, null: false
      t.integer :times_fooled, default: 0, null: false
      t.string :rss_guid, null: false

      t.timestamps
    end

    add_index :headlines, :rss_guid, unique: true
    add_index :headlines, :source
  end
end
