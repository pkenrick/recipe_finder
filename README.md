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



============ Original Brief Below ============



# Problem statement

### _It's dinner time!_ Create an application that helps users find the most relevant recipes that they can prepare with the ingredients that they have at home

## Objective

Deliver a prototype web application to answer the above problem statement.

__✅ Must have's__

- A back-end with Ruby on Rails (If you don't know Ruby on Rails, refer to the FAQ)
- A SQL-compliant relational database
- A well-thought user experience

__🚫 Don'ts__

- Excessive effort in styling
- Features which don't directly answer the above statement
- Over-engineer your prototype

## Deliverable

- The codebase should be pushed on the current GitHub private repository.
- 2 or 3 user stories that address the statement in your repo's `README.md`.
- The application accessible online (a personal server, fly.io or something else).
- Submission of the above via [this form](https://forms.gle/siH7Rezuq2V1mUJGA).
- If you're on Mac, make sure your browser has [permission to share the screen](https://support.apple.com/en-al/guide/mac-help/mchld6aa7d23/mac).


## Data

Please start from the following dataset to perform the assignment:
[english-language recipes](https://pennylane-interviewing-assets-20220328.s3.eu-west-1.amazonaws.com/recipes-en.json.gz) scraped from www.allrecipes.com with [recipe-scrapers](https://github.com/hhursev/recipe-scrapers)

Download it with this command if the above link doesn't work:
```sh textWrap
wget https://pennylane-interviewing-assets-20220328.s3.eu-west-1.amazonaws.com/recipes-en.json.gz && gzip -dc recipes-en.json.gz > recipes-en.json
```

## FAQ

<details>
<summary><i>I'm a back-end developer or don't know React, what do I do?</i></summary>

Just make the simplest UI, style isn't important and server rendered HTML pages will do!
</details>

<details>
<summary><i>Can I have a time extension for the test?</i></summary>

No worries, we know that unforeseen events happen, simply reach out to the recruiter you've been
talking with to discuss this.
</details>

<details>
<summary><i>Can I transform the dataset before seeding it in the DB</i></summary>

Absolutely, feel free to post-process the dataset as needed to fit your needs.
</details>

<details>
<summary><i>Should I rather implement option X or option Y</i></summary>

That decision is up to you and part of the challenge. Please document your choice
to be able to explain your reflexion and choice to your interviewer for the
challenge debrief.
</details>

<details>
<summary><i>I tried to make it available online but can't make it work</i></summary>

Don't overinvest time (or money) on this if you really can't figure it out and we'll
assess over your local version. Please make sure everything is working smoothly
locally before your debrief interview.
</details>

<details>
<summary><i>I don't know <b>Ruby on Rails</b></i></summary>

That probably means you're applying for a managerial position, so it's fine to
pick another language of your choice to perform this task.
</details>
