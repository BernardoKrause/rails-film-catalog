class Movie < ApplicationRecord
  validates :title, presence: true

  has_one_attached :poster

  validate :poster_format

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