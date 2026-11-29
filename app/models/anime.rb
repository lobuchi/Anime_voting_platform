class Anime < ApplicationRecord
  # Associations
  has_many :votes, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :watch_statuses, dependent: :destroy

  # Enum for airing status
  enum :airing_status, {
    airing:    "airing",
    completed: "completed"
  }, default: "completed", prefix: true

  # Validations
  validates :title, presence: true
  # Prevent saving if Kitsu doesn't have an image for this title
  validate :kitsu_cover_presence

  # Auto-fetch cover from Kitsu on creation (before validation so it's ready for the check)
  before_validation :fetch_kitsu_cover, if: -> { kitsu_image_url.blank? }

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

  # Fetch the image from Kitsu API based on the exact title
  def fetch_kitsu_cover
    if title.present?
      self.kitsu_image_url = KitsuService.fetch_cover(title)
    end
  end

  # Validation to block the record if no image was found
  def kitsu_cover_presence
    if kitsu_image_url.blank?
      errors.add(:title, "could not be found on Kitsu. Please check the spelling or ensure the anime exists on Kitsu.")
    end
  end
end
