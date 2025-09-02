class Recipe < ApplicationRecord
  has_many :recipe_ingredients
  has_many :ingredients, through: :recipe_ingredients

  attribute :coverage, :float
  attribute :match_ings, :integer
  attribute :total_ings, :integer

  scope :ranked_by_ingredients, ->(names) {
    # Safely interpolate the list once into the CASE expressions
    in_list = ApplicationRecord.send(:sanitize_sql_array, [ "IN (?)", names ]) # => "IN ('flour','milk','egg')"

    match_count_sql = "COUNT(DISTINCT CASE WHEN ingredients.name #{in_list} THEN ingredients.id END)"
    total_count_sql = "COUNT(DISTINCT recipe_ingredients.ingredient_id)"
    coverage_sql    = "CAST(#{match_count_sql} AS float) / NULLIF(#{total_count_sql}, 0)"

    joins(:ingredients)
      .select(
        "recipes.*",
        "#{match_count_sql} AS match_ings",
        "#{total_count_sql} AS total_ings",
        "#{coverage_sql}    AS coverage"
      )
      .group("recipes.id")
      .having("#{match_count_sql} >= 1")
      .order(Arel.sql("coverage DESC NULLS LAST, ratings DESC NULLS LAST, cook_minutes ASC NULLS LAST, prep_minutes ASC NULLS LAST, recipes.id ASC"))
  }

  # Note to reviewer: I found it easier to first come up with the SQL required
  # to fetch relevant recipes, then convert it in to the 'scope' above. That
  # SQL looked like this:
  #
  # SELECT recipes.*,
  #        COUNT(DISTINCT recipe_ingredients.ingredient_id) AS total_ingredients,
  #        COUNT(DISTINCT CASE WHEN ingredients.name IN <names_array> THEN ingredients.id END) AS matching_ingredients,
  #        CAST(
  #          COUNT(DISTINCT CASE WHEN ingredients.name IN <names array> THEN ingredients.id END) AS float
  #        ) / NULLIF(COUNT(DISTINCT recipe_ingredients.ingredient_id), 0) AS coverage
  # FROM recipes
  # JOIN recipe_ingredients ON recipe_ingredients.recipe_id = recipes.id
  # JOIN ingredients ON ingredients.id = recipe_ingredients.ingredient_id
  # GROUP BY recipes.id
  # HAVING COUNT(DISTINCT CASE WHEN ingredients.name IN <names array> THEN ingredients.id END) >= 1
  # ORDER BY coverage DESC NULLS LAST,
  #          ratings DESC NULLS LAST,
  #          cook_minutes ASC NULLS LAST,
  #          prep_minutes ASC NULLS LAST,
  #          recipes.id ASC;
end
