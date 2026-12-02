# frozen_string_literal: true

require "test_helper"
require "cutter/github/bisect_branches"
require "support/installation_test_case"

class GitHubAppTokenMaskTest < InstallationTestCase
  MASK = "::add-mask::#{CannedApp::TOKEN}".freeze
  BRANCHES = "GET /repos/acme/invoice/git/matching-refs/heads/bisect/"

  def test_masks_the_token_as_soon_as_it_is_minted
    token = masking

    assert_equal [CannedApp::TOKEN, [MASK]], [token.minted, written.grep(/add-mask/)]
  end

  def test_masks_the_token_once_however_often_it_is_used
    token = masking
    token.with { nil }
    token.connection

    assert_equal [MASK], written.grep(/add-mask/)
  end

  def test_masks_nothing_until_it_mints
    masking

    assert_empty written
  end

  def test_masks_before_git_gets_the_token
    shown = masking.with { written }

    assert_equal [MASK], shown.grep(/add-mask/)
  end

  def test_masks_after_the_requests_that_mint_and_before_any_request_the_token_makes
    stand_in.on("#{BRANCHES}?", [])
    Cutter::GitHub::BisectBranches.new(masking.connection, "repos/acme/invoice").names

    assert_equal [*[INSTALLATION, TOKENS].map { logged(it) }, MASK, logged("#{BRANCHES}?per_page=100")], written
  end

  private

  def written = log.string.lines(chomp: true)

  def logged(line) = "Cutter: #{line.sub(' ', " #{stand_in.url}")}"

  def masking
    # The step writes to the stream the connection logs to, so that the
    # order of a mask and of a request shows.
    app_token(AppKey::PEM, log)
  end
end
