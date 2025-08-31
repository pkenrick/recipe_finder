# require "pp"
# require Rails.root.join("lib/ingredient_normalizer.rb")

namespace :data do
  desc "Import recipes from db/data/recipes-en.json"
  task :import => :environment do
    file_path = Rails.root.join("db/data/recipes-en.json")
    file = File.read(file_path)

    puts "Parsing file..."
    data = JSON.parse(file)
    puts "File parsed. Found #{data.count} recipes."

    created, updated, skipped = 0, 0, 0

    start = Time.now
    data.first(10).each_with_index do |r, i| # TODO: expand this to all recipes - just using first 10 for testing
      title  = r["title"].to_s.strip
      author = r["author"].to_s.strip.presence

      # --- Create Recipe record ---

      recipe = Recipe.find_or_initialize_by(title: r["title"], author: r["author"])
      recipe.assign_attributes(
        category: r["category"].to_s.strip.presence,
        cuisine:  r["cuisine"].to_s.strip.presence,
        image_url: r["image"].to_s.strip.presence,
        cook_minutes: r["cook_time"],
        prep_minutes: r["prep_time"],
        ratings: r["ratings"],
      )
      
      if recipe.new_record?
        recipe.save!
        created += 1
      elsif recipe.changed?
        recipe.save!
        created += 1
      else
        skipped += 1
      end

      # --- Create Ingredient records and RecipeIngredient records linking ingregients to recipe ---

      (r["ingredients"] || []).each do |i|
        original_ingredient_text = i.dup
        IngredientNormalizer.normalize(i)
        ingredient = Ingredient.find_or_create_by(name: i)

        RecipeIngredient.find_or_create_by(recipe: recipe, ingredient: ingredient, ingredient_text: original_ingredient_text)
      end
      
      puts "  Imported #{i + 1}/#{data.size}"
    rescue => e
      warn "Error on recipe #{title.inspect}: #{e.class} #{e.message}"
    end

    duration = (Time.now - start).round(1)
    puts "Completed in #{duration}s – created: #{created}, updated: #{updated}, skipped: #{skipped}"
  end
end