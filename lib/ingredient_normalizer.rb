module IngredientNormalizer
  FRACTIONS = '¼½¾⅐⅑⅒⅓⅔⅕⅖⅗⅘⅙⅚⅛⅜⅝⅞'
  UNITS = %w[
    cup cups tablespoon tablespoons teaspoon teaspoons package packages can cans bottle bottles
    ounce ounces oz slice slices
  ]
  TRIVIAL_WORDS = %w[or more as needed of and divided]
  FORM = %w[
    chopped dry active warm cold hot ground scalded mashed beaten cubed fresh refrigerated shredded overripe packed
  ]

  QTY_REGEX = %r{
      \A
      (?:
        \d+\s+\d+/\d+     | # mixed number, e.g. "1 1/2"
        \d+/\d+           | # fraction, e.g. "1/2"
        [#{FRACTIONS}]    | # unicode vulgar fraction, e.g. "½"
        \d+(?:\.\d+)?     | # integer or decimal, e.g. "2" or "2.5"
        \d+\s*[-–]\s*\d+    # range like "1-2" or "1–2"
      )
    }ix
  UNIT_REGEX = /(?:#{UNITS.join('|')})\b/i
  FORM_REGEX = /(?:#{FORM.join('|')})\b/i
  TRIVIAL_WORDS_REGEX = /\b(?:#{TRIVIAL_WORDS.join('|')})\b/i

  def self.normalize(input)
    s = input.to_s.dup
    normalize!(s)
    s
  end

  def self.normalize!(ingredient_text)
    # Step 1: remove quantities (handles "1", "1-2", "1–2", "1 1/2", "1/2", "½", "2.5")
    strip_quantities(ingredient_text)

    # Step 2: remove units
    strip_units(ingredient_text)

    # Step 3: remove form
    strip_form(ingredient_text)

    # Step 4: remove everything in parentheses
    strip_parentheses(ingredient_text)

    # Step 5: remove trivial words
    strip_trivial_words(ingredient_text)

    # Step 6: final tidy up
    ingredient_text.downcase!
    ingredient_text.gsub!(/\s+/, " ")
    ingredient_text.strip!
    ingredient_text.gsub!(/\A[[:punct:]\s]+|[[:punct:]\s]+\z/, "") 

    # Step 7: Return result (fallback to original string if substitution worked "too well"
    ingredient_text.empty? ? ingredient_text.downcase.strip : ingredient_text
  end

  def self.strip_quantities(s)
    loop do
      before = s.dup
      s.sub!(QTY_REGEX, "")
      s.strip!
      break if s == before
    end
  end

  def self.strip_units(s)
    loop do
      before = s.dup
      s.sub!(UNIT_REGEX, "")
      s.strip!
      break if s == before
    end
  end

  def self.strip_parentheses(s)
    s.gsub!(/\([^)]*\)/, " ")
    s.squeeze!(" ")
    s.strip!
  end

  def self.strip_form(s)
    loop do
      before = s.dup
      s.sub!(FORM_REGEX, "")
      s.strip!
      break if s == before
    end
  end

  def self.strip_trivial_words(s)
    loop do
      before = s.dup
      s.sub!(TRIVIAL_WORDS_REGEX, "")
      s.strip!
      break if s == before
    end
  end
end