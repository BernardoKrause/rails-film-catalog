class CreateComments < ActiveRecord::Migration[8.0]
  def change
    create_table :comments do |t|
      t.string :name
      t.text :content
      t.references :movie, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.boolean :anonymous, default: false

      t.timestamps
    end
  end
end
