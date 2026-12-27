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
          environment: scoop
        secrets:
          bucket-key: ${{ secrets.SCOOP_BUCKET_KEY }}
  YAML

  def test_plans_the_bucket_its_key_and_the_first_manifest
    release("invoice-x64-mingw-ucrt.zip")
    connect("--dry-run")

    assert_equal 0, status
    ["environment scoop", "SCOOP_BUCKET_KEY", "bucket/invoice.json  write it for 1.2.0"].each do
      assert_includes out, it
    end
  end

  private

  def release(*names) = owner.release(*names)
end
