class Comment < ApplicationRecord
  belongs_to :movie
  belongs_to :user, optional: true

  validates :content, presence: true
  validates :name, presence: true, if: :anonymous?
  validates :user_id, presence: true, unless: :anonymous?

  default_scope { order(created_at: :desc) }

  def anonymous?
    self[:anonymous] == true
  end

  def commenter_name
    if anonymous?
      name.presence

    else
      user&.email
    end
  end

  def editable_by?(current_user)
    return false unless current_user 
    movie.user == current_user
  end
end
