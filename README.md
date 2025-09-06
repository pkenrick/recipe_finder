# Submission overview

## User stories
- **Search by ingredients**: Enter a comma-separated list of ingredients to find relevant recipes you can make with what you have.
- **Ranked results**: See results ordered by ingredient coverage, then ratings and total time so the most achievable recipes appear first.
- **Recipe details**: Open a recipe to view details and its original ingredient list.

## Live demo
- **URL**: https://recipe-finder-divine-moon-2275.fly.dev/ 

*NOTE: It's a free deployment that goes cold after about 5 mins and sometimes it takes a few pokes to wake it up again - please be patient :)*

## Local Setup
- **Prerequisites**: Ruby 3.3+, SQLite 3
- **Setup**:
```bash
bundle install
bin/rails db:setup
bin/rails data:import # I've committed the json file containing the recipe data for ease of set up
bin/rails s
```

## Example searches
- `egg, milk, flour`
- `chicken breast, garlic, lemon`
- `tomato, basil, mozzarella`

## Design choices and trade-offs
- **Ranking**: User sees all results that have a least one matching ingredient, ordered by coverage (a computed attribute by doing matched_ingredients / total_ingredients) DESC, then ratings DESC, then total time ASC.  
- **Ingredient normalization during import**: I am using my IngredientNormalizer module to normalize each ingredient string for matching while preserving the original `ingredient_text` for display.  I've noticed some records that don't normalize properly, but for prototype, it works sufficiently well.
- **Ingredient normalization during search**: I've also reused my IngredientNormalizer module to normalize user inputted ingredients.
- **Pagination**: 20 results per page using Kaminari gem.
- **Indexes**: Unique index on `ingredients.name`, and an index on `recipes(title, author)` to support dedupe/upsert behavior.
- **Simplicity**: I've implemented a very basic UI: server-rendered views with Importmap and old-school bootstrap styling.
- **Tests**: As this is a prototype, I've added just a few tests to ensure the key functionality is working: ingredient normalizer, the custom scope on the recipe model, and the request in the recipe controller.


## Potential Improvements
- **Performance**: If our recipe dataset gets big, fetching relevant recipes in the deeper pages (i.e. a bigger "offset") might become slow using the current scope.  There is another option: "key pagination" which is more complex but doesn't use an offset.
- **User Experience**: If I had some more time I would implement a "multi-select" on the search input.  This would give the user instant feedback as to whether their ingredient was valid (i.e. in our database).
