# frozen_string_literal: true

require "test_helper"
require "support/tap_test_case"

class HomebrewTapUnchangedTest < TapTestCase
  BETA = "v2.0.0-beta.1 is a pre-release, which nobody gets who asks for no version, so Cutter leaves it out of " \
         "Homebrew, in acme/shelf\n"
  NO_PROGRAM = "the release pdf/v1.3.0 has no file that a program is installed from there, so Cutter published " \
               "nothing of it to Homebrew, in acme/shelf\n"

  def test_leaves_a_formula_with_the_version_or_a_higher_one
    %w[v1.2.0 v1.1.9].each do |tag|
      assert_equal "acme/shelf has invoice 1.2.0, so Cutter changed nothing there for #{tag}\n",
                   summary(tag)
    end
  end

  def test_leaves_a_pre_release_out = assert_equal(BETA, summary("v2.0.0-beta.1"))

  def test_says_that_a_package_is_no_program
    assert_equal NO_PROGRAM, summary("pdf/v1.3.0", files: { "pdf-1.3.0.gem" => "gem" })
  end

  private

  def summary(tag, **)
    RecipeServer.serve(THERE) do |server|
      publish(server, tag:, **)

      assert_equal 1, server.shas.size
    end
    ran.summary
  end
end
