class RecipesController < ApplicationController
  def index
    results_per_page = 20

    scope = if params[:q].present?
      @searched = true
      ingredient_list = params[:q].split(",").map(&:strip)
      normalized_list = ingredient_list.map(&IngredientNormalizer.method(:normalize))
      Recipe.ranked_by_ingredients(ingredient_list)
    else
      Recipe.order(ratings: :desc, title: :asc)
    end

    @recipes = scope.page(params[:page]).per(results_per_page)
  end

  def show
    @recipe = Recipe.find(params[:id])
  end
end
