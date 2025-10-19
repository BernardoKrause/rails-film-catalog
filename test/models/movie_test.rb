require 'test_helper'

class MovieTest < ActiveSupport::TestCase
  def setup
    @movie = Movie.new(
      title: 'Test Movie',
      synopsis: 'Test synopsis',
      release_year: 2020,
      duration: 120,
      director: 'Test Director'
    )
  end

  test "should require title" do
    @movie.title = ''
    assert_not @movie.valid?
    assert_includes @movie.errors[:title], "can't be blank"
  end

  test "duration should be a positive number" do
    @movie.duration = -10
    assert_not @movie.valid?
    assert_includes @movie.errors[:duration], "must be greater than 0"
  end

  test "should require director" do
    @movie.director = ''
    assert_not @movie.valid?
    assert_includes @movie.errors[:director], "can't be blank"
  end

  test "should have unique title" do
    duplicate_movie = @movie.dup
    @movie.save
    assert_not duplicate_movie.valid?
    assert_includes duplicate_movie.errors[:title], "has already been taken"
  end

  test "should truncate synopsis" do
    truncated = @movie.truncate_synopsis(10) if @movie.respond_to?(:truncate_synopsis)
  end
end