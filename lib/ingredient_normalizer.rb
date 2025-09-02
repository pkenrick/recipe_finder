module IngredientNormalizer
  FRACTIONS = "¼½¾⅐⅑⅒⅓⅔⅕⅖⅗⅘⅙⅚⅛⅜⅝⅞"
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
    s = input.to_s

    # Step 1: remove quantities (handles "1", "1-2", "1–2", "1 1/2", "1/2", "½", "2.5")
    s = strip_quantities(s)

    # Step 2: remove units
    s = strip_units(s)

    # Step 3: remove form
    s = strip_form(s)

    # Step 4: remove everything in parentheses
    s = strip_parentheses(s)

    # Step 5: remove trivial words
    s = strip_trivial_words(s)

    # Step 6: final tidy up
    s = s.downcase
    s = s.gsub(/\s+/, " ")
    s = s.strip
    s = s.gsub(/\A[[:punct:]\s]+|[[:punct:]\s]+\z/, "")

    s
  end

  def self.strip_quantities(s)
    out = s.dup
    loop do
      new_out = out.sub(QTY_REGEX, "")
      new_out = new_out.strip
      break if new_out == out
      out = new_out
    end
    out
  end

  def self.strip_units(s)
    out = s.dup
    loop do
      new_out = out.sub(UNIT_REGEX, "")
      new_out = new_out.strip
      break if new_out == out
      out = new_out
    end
    out
  end

  def self.strip_parentheses(s)
    out = s.gsub(/\([^)]*\)/, " ")
    out = out.squeeze(" ")
    out.strip
  end

  def self.strip_form(s)
    out = s.dup
    loop do
      new_out = out.sub(FORM_REGEX, "")
      new_out = new_out.strip
      break if new_out == out
      out = new_out
    end
    out
  end

  def self.strip_trivial_words(s)
    out = s.dup
    loop do
      new_out = out.sub(TRIVIAL_WORDS_REGEX, "")
      new_out = new_out.strip
      break if new_out == out
      out = new_out
    end
    out
  end
end
