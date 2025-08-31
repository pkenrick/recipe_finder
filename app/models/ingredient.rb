class Ingredient < ApplicationRecord
  has_many :recipe_ingredients
  has_one :recipe, through: :recipe_ingredients
end
