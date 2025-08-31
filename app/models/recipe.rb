class Recipe < ApplicationRecord
  has_many :recipe_ingredients
  has_many :ingredients, through: :recipe_ingredients

  scope :ranked_by_ingredients, ->(names) {
    # Safely interpolate the list once into the CASE expressions
    in_list = ApplicationRecord.send(:sanitize_sql_array, ["IN (?)", names]) # => "IN ('flour','milk','egg')"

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
end
