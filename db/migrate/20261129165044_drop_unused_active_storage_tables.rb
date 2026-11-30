class DropUnusedActiveStorageTables < ActiveRecord::Migration[8.0]
   def change
    # Only drop if they exist, to prevent errors if they were never created
    drop_table :active_storage_variant_records, if_exists: true
    drop_table :active_storage_attachments, if_exists: true
    drop_table :active_storage_blobs, if_exists: true
  end

end
