class CreateMovieImports < ActiveRecord::Migration[8.0]
  def change
    create_table :movie_imports do |t|
      t.references :user, null: false, foreign_key: true
      t.string :file_name
      t.string :status
      t.integer :total_rows
      t.integer :processed_rows
      t.text :error_message

      t.timestamps
    end
  end
end
