class CreateRecipeIngredients < ActiveRecord::Migration[8.0]
  def change
    create_table :recipe_ingredients do |t|
      t.references :recipe, null: false, foreign_key: true
      t.references :ingredient, null: false, foreign_key: true
      t.string :ingredient_text

      t.timestamps

    end
    
    add_index :recipe_ingredients, [:recipe_id, :ingredient_id, :ingredient_text], unique: true, name: "idx_recipe_ings_unique_triplet"
  end
end
