class CommentsController < ApplicationController
  before_action :set_movie
  before_action :set_comment, only: [ :edit, :update, :destroy ]
  before_action :authorize_edit, only: [ :edit, :update ]
  before_action :authorize_destroy, only: [ :destroy ]

  def create
    @comment = @movie.comments.new(comment_params)

    if current_user
      @comment.user = current_user
      @comment.anonymous = false
    else
      @comment.anonymous = true
    end

    if @comment.save
      redirect_to @movie, notice: "Comment was successfully added."
    else
      redirect_to @movie, alert: "Error adding comment: #{@comment.errors.full_messages.join(", ")}"
    end
  end

  def edit
  end

  def update
    if @comment.update(comment_params)
      redirect_to @comment.movie, notice: "Comment was successfully updated."
    else
      render :edit
    end
  end

  def destroy
    @comment = @movie.comments.find(params[:id])
    if current_user && (current_user == @comment.user || current_user.admin?)
      @comment.destroy
      redirect_to @movie, notice: "Comment was successfully deleted."
    else
      redirect_to @movie, alert: "You are not authorized to delete this comment."
    end
  end

  private
    def set_movie
      @movie = Movie.find(params[:movie_id])
    end

    def set_comment
      @comment = @movie.comments.find(params[:id])
    end

    def comment_params
      params.require(:comment).permit(:content, :name, :anonymous)
    end

    def authorize_edit
      unless @comment.editable_by?(current_user)
        redirect_to @comment.movie, alert: "You can only edit comments on your own movies."
      end
    end

    def authorize_destroy
      unless @comment.editable_by?(current_user) || @comment.user == current_user
        redirect_to @comment.movie, alert: "You are not authorized to delete this comment."
      end
    end
end
