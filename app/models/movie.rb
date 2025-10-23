class Movie < ApplicationRecord
  validates :title, presence: true
  validates :synopsis, presence: true
  validates :release_year, presence: true, numericality: { 
    only_integer: true, 
    greater_than_or_equal_to: 1888, 
    less_than_or_equal_to: Date.today.year 
  }
  validates :duration, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :director, presence: true
  
  validate :poster_format

  has_one_attached :poster

  has_many :comments, dependent: :destroy
  has_many :movie_categories, dependent: :destroy
  has_many :categories, through: :movie_categories
  
  belongs_to :user

  accepts_nested_attributes_for :movie_categories, allow_destroy: true

  private
    def poster_format
      return unless poster.attached?

      unless poster.byte_size <= 1.megabyte
        errors.add(:poster, 'is too big. Maximum size is 1MB.')
      end

      unless poster.content_type.in?(%w[image/jpeg image/png image/jpg])
        errors.add(:poster, 'must be a JPEG, PNG, or JPG image')
      end
    end
end