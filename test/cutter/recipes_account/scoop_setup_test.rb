# frozen_string_literal: true

require "test_helper"
require "cutter/recipes_account/scoop"
require "support/connect_recipes_test_case"

class ScoopSetupTest < ConnectRecipesTestCase
  CHANNEL = "scoop"
  KIND = Cutter::RecipesAccount::SCOOP
  REPOSITORY = "acme/scoop-bucket"
  JOB = <<~YAML
    on: push
    jobs:
      scoop:
        uses: setdef/Cutter/.github/workflows/scoop.yml@v2.6.0
        with:
          releases: x
          app-id: ${{ vars.CUTTER_APP_ID }}
          app-environment: cutter
        secrets:
          app-private-key: ${{ secrets.CUTTER_APP_PRIVATE_KEY }}
  YAML

  def test_plans_the_bucket_and_the_first_manifest
    github.on("GET /repos/acme/scoop-bucket", {}, 404)
    release("invoice-x64-mingw-ucrt.zip")
    connect("--dry-run")

    assert_equal 0, status
    assert_match(%r{acme/scoop-bucket    make the public repository\n  bucket/invoice\.json  write it for 1\.2\.0}, out)
  end

  private

  def release(*names) = owner.release(*names)
end
