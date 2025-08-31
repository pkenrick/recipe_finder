class RecipesController < ApplicationController
  def index
    @recipes = Recipe.order(ratings: :desc, title: :asc)
  end

  def show
    @recipe = Recipe.find(params[:id])
  end
end
