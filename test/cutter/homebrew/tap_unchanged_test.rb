# frozen_string_literal: true

require "test_helper"
require "support/tap_test_case"

class HomebrewTapUnchangedTest < TapTestCase
  BETA = "v2.0.0-beta.1 is a pre-release, which nobody gets who asks for no version, so Cutter leaves it out of " \
         "Homebrew, in acme/shelf\n"
  NO_PROGRAM = "the release pdf/v1.3.0 has no file that a program is installed from there, so Cutter published " \
               "nothing of it to Homebrew, in acme/shelf\n"

  VERSIONED = { "invoice-1.3.0-x86_64-linux.tar.gz" => "linux" }.freeze
  KEPT_OUT = "the name invoice-1.3.0-x86_64-linux.tar.gz has the version before the platform; name the archive " \
             "without it, or write the first formula by hand"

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

  def test_says_that_a_name_has_the_version_when_that_leaves_no_first_formula
    RecipeServer.serve({ "README.md" => "x" }) do |server|
      publish(server, files: VERSIONED)

      assert_equal ["Cutter can't publish v1.3.0 to Homebrew: #{KEPT_OUT}"], ran.warnings
    end
  end

  def test_says_it_of_a_package_without_failing_to_publish_it
    files = { "pdf-1.3.0-x86_64-linux.tar.gz" => "linux" }

    assert_equal "Cutter published nothing of the release pdf/v1.3.0 to Homebrew, in acme/shelf, since " \
                 "#{KEPT_OUT.sub('invoice', 'pdf')}\n", summary("pdf/v1.3.0", files:)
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
