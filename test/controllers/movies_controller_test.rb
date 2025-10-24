require "test_helper"

class MoviesControllerTest < ActionDispatch::IntegrationTest
  include Warden::Test::Helpers

  setup do
    @user = User.create!(
      name: "Test User",
      email: "test@email.com",
      password: "password",
      password_confirmation: "password"
    )
    @movie = Movie.create!(
      title: "Inception2",
      synopsis: "A thief who steals corporate secrets through dream-sharing technology.",
      release_year: 2010,
      duration: 148,
      director: "Director A",
      user: @user
    )
    @movie_params = {
      title: "The Matrix2",
      synopsis: "A computer hacker learns from mysterious rebels about the true nature of his reality.",
      release_year: 1999,
      duration: 136,
      director: "The Wachowskis",
      user: @user
    }
    @category1 = Category.create!(name: "Sci-Fi")
    @movie.categories << @category1
  end

  teardown do
    Warden.test_reset!
  end

  test "should paginate movies with 6 per page" do
    7.times { |i| Movie.create!(@movie_params.merge(title: "Movie #{i}")) }
    get movies_url
    assert_response :success
    assert_select ".movie-card", 6
    assert_select ".pagination"
  end

  test "should destroy movie" do
    login_as @user
    assert_difference("Movie.count", -1) do
      delete movie_url(@movie)
    end
    assert_redirected_to movies_url
    assert_equal "Movie was successfully destroyed.", flash[:notice]
  end

  test "should filter by category" do
    get movies_url, params: { category_id: @category1.id }
    assert_response :success
    assert_select ".movie-title", text: "Inception2"
    refute_select ".movie-title", text: "Comedy Movie 2022"
  end

  test "should filter by release year" do
    get movies_url, params: { release_year: 2010 }
    assert_response :success
    assert_select ".movie-title", text: "Inception2"
    refute_select ".movie-title", text: "Comedy Movie 2022"
  end

  test "should filter by director" do
    get movies_url, params: { director: "Director A" }
    assert_response :success
    assert_select ".movie-title", text: "Inception2"
    refute_select ".movie-title", text: "Comedy Movie 2022"
  end

  test "should filter by category and year" do
    get movies_url, params: { category_id: @category1.id, release_year: 2010 }
    assert_response :success
    assert_select ".movie-title", text: "Inception2"
    refute_select ".movie-title", text: "Comedy Movie 2022"
  end

  test "should filter by category and director" do
    get movies_url, params: { category_id: @category1.id, director: "Director A" }
    assert_response :success
    assert_select ".movie-title", text: "Inception2"
    refute_select ".movie-title", text: "Comedy Movie 2022"
  end

  test "should filter by all criteria" do
    get movies_url, params: { 
      category_id: @category1.id, 
      release_year: 2010, 
      director: "Director A" 
    }
    assert_response :success
    assert_select ".movie-title", text: "Inception2"
    refute_select ".movie-title", text: "Comedy Movie 2022"
  end

  test "should set instance variables for filters" do
    get movies_url, params: { category_id: @category1.id, release_year: 2010 }
    
    assert_equal @category1.id, assigns(:selected_category).to_i
    assert_equal 2010, assigns(:selected_year).to_i
    assert_not_nil assigns(:categories)
    assert_not_nil assigns(:years)
    assert_not_nil assigns(:directors)
  end
end
