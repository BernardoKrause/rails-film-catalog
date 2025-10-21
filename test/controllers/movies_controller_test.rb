require 'test_helper'

class MoviesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @movie = Movie.create!(
      title: "Inception2",
      synopsis: "A thief who steals corporate secrets through dream-sharing technology.",
      release_year: 2010,
      duration: 148,
      director: "Christopher Nolan"
    )
    @movie_params = {
      title: 'The Matrix2',
      synopsis: 'A computer hacker learns from mysterious rebels about the true nature of his reality.',
      release_year: 1999,
      duration: 136,
      director: 'The Wachowskis'
    }
  end

  test "should paginate movies with 6 per page" do
    7.times { |i| Movie.create!(@movie_params.merge(title: "Movie #{i}")) }
    
    get movies_url
    assert_response :success
    
    assert_select '.movie-card', 6 
    assert_select '.pagination'  
  end

  # DESTROY TESTS
  test "should destroy movie" do
    movie_to_destroy = Movie.create!(@movie_params)
    
    assert_difference('Movie.count', -1) do
      delete movie_url(movie_to_destroy)
    end

    assert_redirected_to movies_url
    assert_equal 'Movie was successfully destroyed.', flash[:notice]
  end
end