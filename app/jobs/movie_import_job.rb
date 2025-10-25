class MovieImportJob < ApplicationJob
  queue_as :default

  def perform(movie_import_id)
    movie_import = MovieImport.find(movie_import_id)
    movie_import.update!(status: "processing")

    require 'csv'

    file_path = Rails.root.join("tmp", "imports", movie_import.file_name)

    begin
      CSV.foreach(file_path, headers: true).with_index(1) do |row, index|
        process_row(row, index, movie_import)
        movie_import.update!(processed_rows: index)
      end
      
      movie_import.update!(status: 'completed')
      send_notification(movie_import, 'Importação concluída com sucesso!')
      
    rescue => e
      movie_import.update!(status: 'failed', error_message: e.message)
      send_notification(movie_import, "Importação falhou: #{e.message}")
    ensure
      File.delete(file_path) if File.exist?(file_path)
    end
  end

  private

  def process_row(row, index, movie_import)
    movie_attributes = {
      title: row['title']&.strip,
      synopsis: row['synopsis']&.strip,
      release_year: row['release_year']&.to_i,
      duration: row['duration']&.to_i,
      director: row['director']&.strip,
      user_id: movie_import.user_id
    }
    
    if movie_attributes[:title].blank?
      raise "Linha #{index}: Título é obrigatório"
    end
    
    movie = Movie.new(movie_attributes)
    
    unless movie.save
      raise "Linha #{index}: #{movie.errors.full_messages.join(', ')}"
    end
    
    if row['categories'].present?
      category_names = row['categories'].split(',').map(&:strip)
      category_names.each do |category_name|
        category = Category.find_or_create_by(name: category_name)
        movie.categories << category
      end
    end
  end
  
  def send_notification(movie_import, message)
    UserMailer.movie_import_notification(movie_import.user, movie_import, message).deliver_later
  end
end