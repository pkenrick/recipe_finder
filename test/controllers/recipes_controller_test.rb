require "test_helper"

class RecipesControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get recipes_url
    assert_response :success
  end

  test "search shows coverage when results present" do
    flour = Ingredient.create!(name: "flour")
    egg   = Ingredient.create!(name: "egg")

    r1 = Recipe.create!(title: "Pancakes", author: "A", ratings: 4.0)
    RecipeIngredient.create!(recipe: r1, ingredient: flour, ingredient_text: "1 cup flour")
    RecipeIngredient.create!(recipe: r1, ingredient: egg,   ingredient_text: "2 eggs")

    get recipes_url, params: { q: "flour, egg" }
    assert_response :success

    # Should render coverage percentage and counts
    assert_match(/ingredients available/, @response.body)
  end
end
