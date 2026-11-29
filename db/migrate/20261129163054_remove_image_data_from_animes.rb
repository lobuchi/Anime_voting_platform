class RemoveImageDataFromAnimes < ActiveRecord::Migration[8.0]
  def change
    remove_column :animes, :image_data, :text
  end
end
