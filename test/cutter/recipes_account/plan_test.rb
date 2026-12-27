# frozen_string_literal: true

require "test_helper"
require "support/connect_recipes_test_case"
require "support/invoice_formula"

class RecipesPlanTest < ConnectRecipesTestCase
  PLAN = <<~TEXT
    cutter connect homebrew will, for acme/invoice and its workflow ci.yml:
      acme/homebrew-tap     make the public repository
      environment homebrew  make or limit it for runs of trunk, release/*, v* alone, unless it has branch rules
      HOMEBREW_TAP_KEY      make a deploy key that may write to acme/homebrew-tap, and keep it as this secret, unless both are there
      Formula/invoice.rb    write it for 1.2.0
    The key can change every file of acme/homebrew-tap, and reaches no other repository. It doesn't end. To take it
    back, delete it at https://github.com/acme/homebrew-tap/settings/keys.
    cutter does this as you, through gh, GitHub's command line, and never sees your login.

    Next, run cutter connect homebrew without --dry-run.
  TEXT
  PACKAGES = <<~YAML
    trunk: main
    packages:
      - prefix: invoice/
        changelog: invoice/CHANGELOG.md
      - prefix: pdf/
        changelog: pdf/CHANGELOG.md
  YAML

  def test_says_what_it_will_do_and_what_the_key_reaches_and_does_nothing
    github.on("GET /repos/acme/homebrew-tap", {}, 404)
    connect("--dry-run")

    assert_equal PLAN, out
    assert_equal [0, []], [status, hub.asked]
  end

  def test_leaves_out_the_repository_and_the_formula_that_are_there
    owner.fill({ InvoiceFormula::PATH => InvoiceFormula::TEXT })
    connect("--dry-run")

    refute_match(/make the public|write it for/, out)
  end

  def test_writes_no_formula_before_the_first_release
    owner.release
    connect("--dry-run")

    refute_includes out, "Formula"
  end

  def test_warns_that_every_branch_can_read_the_key_without_an_environment
    connect("--dry-run", files: { WORKFLOW => JOB.sub(/^ +environment: homebrew\n/, "") })

    assert_includes out, "a workflow on any branch of acme/invoice can read the key"
    refute_includes out, "environment homebrew  "
  end

  def test_limits_the_runs_by_the_names_of_the_projects_branches_and_tags
    connect("--dry-run", files: { ".config/cutter.yml" => PACKAGES })

    assert_includes out, "for runs of main, invoice/release/*, pdf/release/*, invoice/v*, pdf/v* alone"
  end
end
