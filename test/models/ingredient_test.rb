require "test_helper"

class IngredientTest < ActiveSupport::TestCase
  test "normalizer removes quantities, units, forms and returns base ingredient" do
    input = "1 1/2 cups chopped onions"
    result = IngredientNormalizer.normalize(input)

    assert_equal "onions", result
    # Ensure non-mutating behavior
    assert_equal "1 1/2 cups chopped onions", input
  end

  test "normalizer handles unicode fractions and parentheses" do
    input = "½ cup basil (fresh)"
    result = IngredientNormalizer.normalize(input)

    assert_equal "basil", result
  end
end
