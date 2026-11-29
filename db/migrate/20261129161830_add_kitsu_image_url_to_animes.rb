class AddKitsuImageUrlToAnimes < ActiveRecord::Migration[8.0]
  def change
    add_column :animes, :kitsu_image_url, :string
  end
end
