require "csv"

class MovieImportsController < ApplicationController
  before_action :authenticate_user!
  
  def index
    @movie_imports = current_user.movie_imports.order(created_at: :desc)
  end
  
  def new
    @movie_import = current_user.movie_imports.new
  end
  
  def create
    if params[:file].blank?
      redirect_to new_movie_import_path, alert: 'Por favor, selecione um arquivo CSV.'
      return
    end
    
    begin
      file_name = "movie_import_#{Time.now.to_i}_#{current_user.id}.csv"
      file_path = Rails.root.join('tmp', 'imports', file_name)
      
      FileUtils.mkdir_p(File.dirname(file_path))
      
      file_content = params[:file].read
      
      unless file_content.valid_encoding?
        file_content = file_content.force_encoding('UTF-8')
        file_content = file_content.encode('UTF-8', invalid: :replace, undef: :replace)
      end
      
      File.binwrite(file_path, file_content)
      
      total_rows = 0
      CSV.foreach(file_path, headers: true) { total_rows += 1 }
      
      @movie_import = current_user.movie_imports.new(
        file_name: file_name,
        status: 'pending',
        total_rows: total_rows,
        processed_rows: 0
      )
      
      if @movie_import.save
        MovieImportJob.perform_later(@movie_import.id)
        redirect_to movie_imports_path, notice: 'Importação iniciada! Você receberá um e-mail quando for concluída.'
      else
        redirect_to new_movie_import_path, alert: "Erro ao iniciar importação: #{@movie_import.errors.full_messages.join(', ')}"
      end
      
    rescue => e
      redirect_to new_movie_import_path, alert: "Erro ao processar arquivo: #{e.message}"
    end
  end
  
  def show
    @movie_import = current_user.movie_imports.find(params[:id])
  end
end