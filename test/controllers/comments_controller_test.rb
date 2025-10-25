require "test_helper"

class CommentsControllerTest < ActionDispatch::IntegrationTest
  include Warden::Test::Helpers

  def setup
    @user = User.create!(
      name: "Test User",
      email: "user1@example.com",
      password: "password123",
      password_confirmation: "password123"
    )

    @other_user = User.create!(
      name: "Other User",
      email: "user2@example.com",
      password: "password123",
      password_confirmation: "password123"
    )

    @movie = Movie.create!(
      title: "Test Movie",
      synopsis: "Test Synopsis",
      release_year: 2023,
      duration: 120,
      director: "Test Director",
      user: @user
    )

    @comment = Comment.create!(
      content: "Test comment from user",
      movie: @movie,
      user: @user
    )

    @other_comment = Comment.create!(
      content: "Test comment from other user",
      movie: @movie,
      user: @other_user
    )
  end

  def teardown
    Warden.test_reset!
  end

  test "should redirect edit when user does not own comment" do
    login_as @other_user
    get edit_movie_comment_url(@movie, @comment)
    assert_redirected_to movie_url(@movie)
    assert_equal "You can only edit comments on your own movies.", flash[:alert]
  end

  test "should create comment when user is logged in with valid parameters" do
    login_as @user
    assert_difference("Comment.count") do
      post movie_comments_url(@movie), params: {
        comment: {
          content: "Great movie!"
        }
      }
    end
    assert_redirected_to movie_url(@movie)
    assert_equal "Comment was successfully added.", flash[:notice]
    assert_equal @user, Comment.last.user
    assert_not Comment.last.anonymous
  end

  test "should not create comment when user is logged in with invalid parameters" do
    login_as @user
    assert_no_difference("Comment.count") do
      post movie_comments_url(@movie), params: {
        comment: {
          content: ""
        }
      }
    end
    assert_redirected_to movie_url(@movie)
    assert_match /Error adding comment/, flash[:alert]
  end

  test "should create anonymous comment when not logged in with valid parameters" do
    logout :user

    assert_difference("Comment.count") do
      post movie_comments_url(@movie), params: {
        comment: {
          content: "Anonymous comment",
          name: "Guest User"
        }
      }
    end

    new_comment = Comment.order(created_at: :desc).first

    assert_redirected_to movie_url(@movie)
    assert_equal "Comment was successfully added.", flash[:notice]
    assert_nil new_comment.user
    assert new_comment.anonymous
    assert_equal "Guest User", new_comment.name
  end

  test "should update comment when user owns comment with valid parameters" do
    login_as @user
    patch movie_comment_url(@movie, @comment), params: {
      comment: {
        content: "Updated comment content"
      }
    }
    assert_redirected_to movie_url(@movie)
    assert_equal "Comment was successfully updated.", flash[:notice]
    @comment.reload
    assert_equal "Updated comment content", @comment.content
  end

  test "should redirect update when user does not own comment" do
    login_as @other_user
    original_content = @comment.content
    patch movie_comment_url(@movie, @comment), params: {
      comment: {
        content: "Updated content"
      }
    }
    assert_redirected_to movie_url(@movie)
    assert_equal "You can only edit comments on your own movies.", flash[:alert]
    @comment.reload
    assert_equal original_content, @comment.content
  end

  test "should destroy comment when user owns comment" do
    login_as @user
    comment_to_delete = Comment.create!(content: "To be deleted", movie: @movie, user: @user)
    assert_difference("Comment.count", -1) do
      delete movie_comment_url(@movie, comment_to_delete)
    end
    assert_redirected_to movie_url(@movie)
    assert_equal "Comment was successfully deleted.", flash[:notice]
  end

  test "should set movie before action" do
    login_as @user
    get edit_movie_comment_url(@movie, @comment)
    assert_equal @movie, assigns(:movie)
  end

  test "should set comment before action" do
    login_as @user
    get edit_movie_comment_url(@movie, @comment)
    assert_equal @comment, assigns(:comment)
  end
end
