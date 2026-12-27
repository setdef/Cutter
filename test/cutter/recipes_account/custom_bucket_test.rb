# frozen_string_literal: true

require "test_helper"
require "cutter/recipes_account/scoop"
require "support/connect_recipes_test_case"
require "support/invoice_formula"

class CustomBucketTest < ConnectRecipesTestCase
  CHANNEL = "scoop"
  KIND = Cutter::RecipesAccount::SCOOP
  REPOSITORY = "acme/tools"
  JOB = <<~YAML
    on: push
    jobs:
      scoop:
        uses: setdef/Cutter/.github/workflows/scoop.yml@v2.8.0
        with: {releases: x, environment: scoop, bucket: acme/tools}
        secrets:
          bucket-key: ${{ secrets.SCOOP_BUCKET_KEY }}
  YAML
  KEYS = "repos/acme/tools/keys"

  def setup
    super
    github.on("GET /repos/acme/tools", { "default_branch" => "trunk" })
    earlier
    hub.say("api --method POST #{KEYS} --input -", '{"id":7}')
    hub.say("secret list --repo acme/invoice --env scoop --json name", '[{"name":"SCOOP_BUCKET_KEY"}]')
  end

  def test_counts_the_key_as_its_own_where_the_bucket_is_scoops_alone
    connect

    assert_empty changes
  end

  def test_keeps_it_where_homebrews_job_names_the_bucket
    with_homebrews_job("ACME/tools")

    assert_equal ["api --method POST #{KEYS} --input -"], changes
  end

  def test_keeps_it_where_only_a_run_knows_homebrews_tap
    with_homebrews_job("${{ vars.TAP }}")

    assert_equal ["api --method POST #{KEYS} --input -"], changes
  end

  def test_keeps_it_where_the_bucket_has_a_formula_of_the_project
    owner.fill({ InvoiceFormula::PATH => InvoiceFormula::TEXT })
    earlier
    connect

    assert_equal ["api --method POST #{KEYS} --input -"], changes
  end

  private

  def earlier
    hub.say("api --method GET #{KEYS}?per_page=100",
            '[{"id":41,"title":"Cutter, for the releases of acme/invoice","read_only":false}]')
  end

  def with_homebrews_job(tap)
    job = "on: push\njobs: {brew: {uses: setdef/Cutter/.github/workflows/homebrew.yml@v2.8.0, " \
          "with: {tap: \"#{tap}\"}}}\n"
    connect(files: { WORKFLOW => JOB, ".github/workflows/brew.yml" => job })
  end

  def changes = hub.asked.grep(%r{(POST|DELETE) repos/acme/tools/keys})
end
