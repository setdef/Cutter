# frozen_string_literal: true

require "test_helper"
require "support/connect_recipes_test_case"

class RecipesUnwrittenTest < ConnectRecipesTestCase
  def test_says_that_a_name_has_the_version_when_that_leaves_no_first_formula
    owner.release("invoice-1.2.0-x86_64-linux.tar.gz")
    connect("--dry-run")

    refute_includes out, "Formula/"
    assert_includes out, "For v1.2.0, the name invoice-1.2.0-x86_64-linux.tar.gz has the version before the " \
                         "platform; name the archive without it, or write the first formula by hand.\n"
  end

  def test_says_nothing_of_a_versioned_name_beside_a_program
    owner.release("invoice-x86_64-linux.tar.gz", "invoice-kit-1.2.0-x86_64-linux.tar.gz")
    connect("--dry-run")

    assert_includes out, "Formula/invoice.rb"
    refute_match(/invoice-kit|by hand/, out)
  end
end
