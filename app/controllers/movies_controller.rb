class MoviesController < ApplicationController
  before_action :set_movie, only: [ :show, :edit, :update, :destroy ]
  before_action :authenticate_user!, only: [ :new, :create, :edit, :update, :destroy ]

  def index
    @categories = Category.all
    @years = Movie.distinct.order(release_year: :desc).pluck(:release_year)
    @directors = Movie.distinct.order(:director).pluck(:director)

    @selected_category = params[:category_id]
    @selected_year = params[:release_year]
    @selected_director = params[:director]
    
    @movies = Movie.all
    
    @movies = @movies.joins(:categories).where(categories: { id: @selected_category }) if @selected_category.present?
    @movies = @movies.where(release_year: @selected_year) if @selected_year.present?
    @movies = @movies.where(director: @selected_director) if @selected_director.present?
    

    @movies = @movies.order(created_at: :desc).paginate(page: params[:page], per_page: 6)
  end

  def show
  end

  def new
    @movie = Movie.new
  end

  def edit
  end

  def create
    @movie = Movie.new(movie_params)
    @movie.user = current_user

    respond_to do |format|
      if @movie.save
        format.html { redirect_to @movie, notice: "Movie was successfully created." }
        format.json { render :show, status: :created, location: @movie }
      else
        format.html { render :new }
        format.json { render json: @movie.errors, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @movie.update(movie_params)
        format.html { redirect_to @movie, notice: "Movie was successfully updated." }
        format.json { render :show, status: :ok, location: @movie }
      else
        format.html { render :edit }
        format.json { render json: @movie.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @movie.destroy
    respond_to do |format|
      format.html { redirect_to movies_url, notice: "Movie was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  private
    def set_movie
      @movie = Movie.find(params[:id])
    end

    def movie_params
      params.require(:movie).permit(:title, :synopsis, :release_year, :duration, :director, :poster, category_ids: [])
    end
end
