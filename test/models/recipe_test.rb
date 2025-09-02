require "test_helper"

class RecipeTest < ActiveSupport::TestCase
  test "ranked_by_ingredients orders by coverage desc then ratings desc" do
    # Ingredients
    flour = Ingredient.create!(name: "flour")
    egg   = Ingredient.create!(name: "egg")
    milk  = Ingredient.create!(name: "milk")

    # Recipes: r1 has 2/3 match, r2 has 1/1 match
    r1 = Recipe.create!(title: "Pancakes", author: "A", ratings: 4.0)
    r2 = Recipe.create!(title: "Omelette", author: "B", ratings: 3.0)

    RecipeIngredient.create!(recipe: r1, ingredient: flour, ingredient_text: "1 cup flour")
    RecipeIngredient.create!(recipe: r1, ingredient: egg,   ingredient_text: "2 eggs")
    RecipeIngredient.create!(recipe: r1, ingredient: milk,  ingredient_text: "1 cup milk")

    RecipeIngredient.create!(recipe: r2, ingredient: egg,   ingredient_text: "2 eggs")

    # Search for flour,egg → r1 coverage=2/3≈0.66; r2 coverage=1/1=1.0 → r2 first
    results = Recipe.ranked_by_ingredients([ "flour", "egg" ]).to_a

    assert_equal [ r2, r1 ], results.to_a

    # If both have same coverage, break ties by ratings desc
    r3 = Recipe.create!(title: "Eggs on Toast", author: "C", ratings: 5.0)
    RecipeIngredient.create!(recipe: r3, ingredient: egg, ingredient_text: "1 egg")

    results = Recipe.ranked_by_ingredients([ "egg" ]).to_a
    assert_equal r3, results.first
  end
end
