# frozen_string_literal: true

require "test_helper"
require "support/connect_test_case"
require "cutter/command_line/github_remote"

class ConnectProjectTest < ConnectTestCase
  CI = ".github/workflows/ci.yml"
  IN_AN_ENVIRONMENT = "#{WORKFLOW}    with:\n      environment: registries\n".freeze

  def test_reads_the_repositorys_name_from_the_remote_origin
    assert_equal "acme/invoice", project({}, &:name)
  end

  def test_reads_each_form_of_address_that_git_takes
    %w[git@github.com:acme/invoice.git https://github.com/acme/invoice https://ada@github.com/acme/invoice.git/
       ssh://git@github.com/acme/invoice.git ssh://git@github.com:22/acme/invoice].each do |address|
      assert_equal "acme/invoice", Cutter::CommandLine::GitHubRemote.new(address).name, address
    end
  end

  def test_refuses_a_clone_of_no_repository_on_github
    [nil, "https://example.com/acme/invoice.git"].each do |origin|
      assert_match(/\Athe clone's remote origin is no repository on github.com/, unnamed(origin))
    end
  end

  def test_finds_the_workflow_of_the_job_that_calls_cutters
    assert_equal ["ci.yml", ""], job({ CI => WORKFLOW }) { [it.workflow, it.environment] }
  end

  def test_finds_the_environment_of_the_job
    assert_equal "registries", job({ CI => IN_AN_ENVIRONMENT }, &:environment)
  end

  def test_takes_two_jobs_that_no_channel_can_tell_apart_for_one
    assert_equal "ci.yml", job({ CI => WORKFLOW + WORKFLOW.lines.last(2).join.sub("canned:", "again:") }, &:workflow)
  end

  private

  def unnamed(origin)
    project({}, origin:) { |found| assert_raises(Cutter::CommandLine::Refusal) { found.name } }.message
  end

  def job(files, &) = project(files) { yield it.job("canned.yml") }
end
