# frozen_string_literal: true

require "test_helper"
require "support/connect_recipes_test_case"

class RecipesWantedTest < ConnectRecipesTestCase
  PASSES = "cutter: the job in #{WORKFLOW} passes no secret of yours as app-private-key; give it " \
           "app-private-key: ${{ secrets.CUTTER_APP_PRIVATE_KEY }} under secrets:, and run this again\n".freeze

  def test_refuses_a_job_that_passes_no_secret_or_another_kind_of_value
    [JOB.sub(/ +secrets:.*\z/m, ""), JOB.sub(/\$\{\{ secrets.*\}\}/, "plain")].each do |job|
      connect(files: { WORKFLOW => job })

      assert_equal [2, PASSES], [status, err]
    end
  end

  def test_takes_the_tap_that_the_job_gives
    github.on("GET /repos/acme/homebrew-tools", {}, 404)
    connect("--dry-run", files: { WORKFLOW => JOB.sub("releases: x", "tap: acme/homebrew-tools") })

    assert_includes out, "  acme/homebrew-tools  make the public repository\n"
  end

  def test_refuses_a_tap_that_is_no_repository
    connect(files: { WORKFLOW => JOB.sub("releases: x", "tap: tools") })

    assert_includes err, "the tap of the job in #{WORKFLOW}, \"tools\", is no owner and name of a repository, such " \
                         "as acme/homebrew-tap\n"
  end
end
