class AddIndexOnRecipesTitleAndAuthor < ActiveRecord::Migration[8.0]
  def change
    add_index :recipes, [ :title, :author ], name: "idx_recipes_on_title_author"
  end
end
