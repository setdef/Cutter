# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"
require "support/files_at_limit"
require "support/refused_try"

class BuildCopBisectUnbranchedTest < BisectTestCase
  # A batch with a commit that changes a workflow file, for a build cop with
  # no App.
  include FilesAtLimit
  include RefusedTry

  PATH = ".github/workflows/_x_<b>\n# Heading.yml"
  SHOWN = ".github/workflows/\\_x\\_\\<b\\> \\# Heading.yml"

  def initialize(name)
    super
    hold(files: { THIRD.sha => [PATH] })
  end

  def test_reports_the_batch_when_github_refuses_the_branch
    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed. To find the commit that broke trunk, the build cop needs " \
                 "`#{BRANCHES.fetch(SECOND)}`. #{THIRD.short} changes #{SHOWN}, so that branch holds a workflow file " \
                 "that trunk doesn't, and it takes a GitHub App to make it: GitHub answered 403 to POST " \
                 "/repos/acme/invoice/git/refs. trunk stays red until a person fixes it.", instead.summary
  end

  def test_reports_the_batch_when_github_refuses_the_branch_of_the_first_commits_parent
    failing(SECOND)
    tried_with(FIRST, [1, "failure"])

    assert_includes instead.summary, "the build cop needs `#{BRANCHES.fetch(PARENT)}`"
    assert_empty github.changes
  end

  def test_reports_a_batch_with_a_commit_whose_files_github_lists_up_to_its_limit
    hold(files: { THIRD.sha => at_limit })

    assert_includes instead.summary, "#{THIRD.short} may change a workflow file, since it changes 3,000 files or more"
  end

  private

  def instead
    forbid(:create_branch)
    decision.take(live).decision
  end
end
