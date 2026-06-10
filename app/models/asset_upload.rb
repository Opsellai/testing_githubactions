class AssetUpload < ApplicationRecord
  belongs_to :user
  has_one_attached :file

  enum asset_type: { text: 0, image: 1, video: 2 }
  enum status: { pending: 0, completed: 1, failed: 2, unsupported: 3 }

  validates :asset_type, presence: true
  validate :file_attached
  validate :file_type_matches_asset_type

  def file_attached
    errors.add(:file, "must be attached") unless file.attached?
  end

  def file_type_matches_asset_type
    return unless file.attached? && asset_type.present?

    case asset_type
    when "text"
      unless file.content_type&.start_with?("text/") || file.filename.extension_with_delimiter == ".txt"
        errors.add(:file, "must be a text file")
      end
    when "image"
      errors.add(:file, "must be an image") unless file.content_type&.start_with?("image/")
    when "video"
      errors.add(:file, "must be a video") unless file.content_type&.start_with?("video/")
    end
  end
end
