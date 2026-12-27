# frozen_string_literal: true

require "test_helper"
require "cutter/rubygems/catalog"
require "support/rubygems_api_test_case"

class RubyGemsCatalogTest < RubyGemsApiTestCase
  VERSIONS = "GET /api/v1/versions/invoice.json"

  def test_names_the_file_of_each_version_and_platform
    stand_in.on(VERSIONS, [{ "number" => "1.1.0", "platform" => "ruby" },
                           { "number" => "1.1.0", "platform" => "x86_64-linux" }])

    assert_equal %w[invoice-1.1.0.gem invoice-1.1.0-x86_64-linux.gem], files
  end

  def test_gives_nil_for_a_gem_that_rubygems_doesnt_have
    stand_in.says(VERSIONS, 404, "This rubygem could not be found.")

    assert_nil files
  end

  def test_refuses_any_other_answer
    stand_in.says(VERSIONS, 503, "Down.")

    assert_refused("RubyGems.org answered 503 to #{VERSIONS}: Down.") { files }
  end

  def test_refuses_an_answer_that_is_no_list
    stand_in.says(VERSIONS, 200, "<html>Sign in to the network</html>")

    assert_refused("RubyGems.org answered 200 to #{VERSIONS}: the answer is no list Cutter can read") { files }
  end

  private

  def files = Cutter::RubyGems::Catalog.new(api).files("invoice")
end
