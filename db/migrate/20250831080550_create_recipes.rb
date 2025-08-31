class CreateRecipes < ActiveRecord::Migration[8.0]
  def change
    create_table :recipes do |t|
      t.string :title
      t.string :author
      t.string :category
      t.string :cuisine
      t.string :image_url
      t.decimal :ratings, precision: 3, scale: 2
      t.integer :prep_minutes
      t.integer :cook_minutes

      t.timestamps
    end
    
    add_index :recipes, :title
  end
end
