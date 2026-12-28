# frozen_string_literal: true

require "test_helper"
require "json"
require "cutter/recipes_account/scoop"
require "support/connect_recipes_test_case"
require "support/invoice_formula"

class SharedRepositoryTest < ConnectRecipesTestCase
  CHANNEL = "scoop"
  KIND = Cutter::RecipesAccount::SCOOP
  REPOSITORY = "acme/homebrew-tap"
  JOB = <<~YAML
    on: push
    jobs:
      scoop:
        uses: setdef/Cutter/.github/workflows/scoop.yml@v2.8.0
        with: {releases: x, environment: scoop, bucket: acme/homebrew-tap}
        secrets:
          bucket-key: ${{ secrets.SCOOP_BUCKET_KEY }}
  YAML
  EARLIER = "Cutter, for the releases of acme/invoice"

  def setup
    super
    there(EARLIER)
    hub.say(ConnectedOwner::ADD, '{"id":7}')
    hub.say("secret list --repo acme/invoice --env scoop --json name", '[{"name":"SCOOP_BUCKET_KEY"}]')
  end

  def test_keeps_a_key_that_can_be_homebrews_and_makes_one_of_its_own
    connect

    asked = hub.asked

    assert_includes asked, ConnectedOwner::ADD
    refute_includes asked, "api --method DELETE #{ConnectedOwner::KEYS}/41"
    assert_equal "Cutter, for the Scoop releases of acme/invoice",
                 JSON.parse(hub.given(ConnectedOwner::ADD)).fetch("title")
  end

  def test_says_that_the_key_stays_and_how_to_be_rid_of_it
    connect

    assert_includes out, "the older key \"#{EARLIER}\" stays, since Homebrew may push with it: cutter connect homebrew"
  end

  def test_replaces_it_once_homebrew_has_a_key_of_its_own
    there(EARLIER, "Cutter, for the Homebrew releases of acme/invoice")
    connect

    assert_includes hub.asked, "api --method DELETE #{ConnectedOwner::KEYS}/41"
    refute_includes out, "stays"
  end

  private

  def there(*titles)
    keys = titles.map.with_index(41) { |title, id| { "id" => id, "title" => title, "read_only" => false } }
    hub.say(ConnectedOwner::LIST, JSON.generate(keys))
  end
end
