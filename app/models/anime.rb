class Anime < ApplicationRecord
  # Associations
  has_many :votes, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :watch_statuses, dependent: :destroy

  # Virtual attribute for Base64 image upload
  attr_accessor :image_file

  # Enum for airing status (prefix prevents method name conflicts)
  enum :airing_status, {
    airing:    "airing",
    completed: "completed"
  }, default: "completed", prefix: true

  # Validations
  validates :title, presence: true
  validate :image_file_presence
  validate :image_file_size

  # Callbacks
  before_save :encode_image, if: -> { image_file.present? }
  # Auto-fetch cover from Kitsu if no image is uploaded (only on creation)
  before_validation :fetch_kitsu_cover, on: :create

  # Helper Methods
  def airing_status_label
    airing_status == "airing" ? "Airing" : "Completed"
  end

  def airing_status_classes
    if airing_status == "airing"
      "bg-green-100 text-green-800 border-green-300"
    else
      "bg-blue-100 text-blue-800 border-blue-300"
    end
  end

  def calculate_rank
    votes.sum(:value)
  end

  def update_score!
    update(score: calculate_rank)
  end

  private

  # Fetch the image from Kitsu API if no file or Base64 data exists
  def fetch_kitsu_cover
    if image_file.blank? && image_data.blank? && kitsu_image_url.blank? && title.present?
      self.kitsu_image_url = KitsuService.fetch_cover(title)
    end
  end

  # Encode uploaded image to Base64 for database storage
  def encode_image
    file = image_file
    base64_string = Base64.strict_encode64(file.read)
    self.image_data = "data:#{file.content_type};base64,#{base64_string}"
  end

  # Validate that we have an image from one of the three sources
  def image_file_presence
    if image_file.blank? && image_data.blank? && kitsu_image_url.blank?
      errors.add(:image_file, "must be uploaded (or a Kitsu cover must be found)")
    end
  end

  # Ensure uploaded files are under 1MB
  def image_file_size
    if image_file.present? && image_file.size > 1.megabyte
      errors.add(:image_file, "must be less than 1MB")
    end
  end
end
