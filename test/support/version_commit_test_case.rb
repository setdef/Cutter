# frozen_string_literal: true

require "support/unfetched_checkout"
require "support/untagged_test_case"

class VersionCommitTestCase < UntaggedTestCase
  # acme/invoice declares its gem's version file, which states the release
  # before the one trunk's commit 4f2a9c1 would release.
  SETTINGS = <<~YAML
    version-files:
      - path: lib/invoice/version.rb
        kind: version.rb
  YAML
  GEM = "lib/invoice/version.rb"

  def initialize(name)
    super
    old = version("0.3.2")
    declare(old)
    @checkout = FakeCheckout.new({ GEM => old })
  end

  private

  attr_reader :checkout

  def run_with(overrides = {}) = super(overrides, ->(_branch) { @checkout })

  def tip(files, answers: [])
    # The branch's tip holds `files`, and git answers its pushes with
    # `answers`.
    @checkout = FakeCheckout.new(files, answers:)
  end

  def unfetched(stderr = "") = @checkout = UnfetchedCheckout.new(stderr)

  def version(number) = %(module Invoice\n  VERSION = "#{number}"\nend\n)

  def declare(text, settings: SETTINGS, **state)
    files = HELD.fetch(:files).merge([".config/cutter.yml", SHA] => settings, [GEM, SHA] => text)
    held(files:, **state)
  end

  def behind(**state)
    # The run's commit has a file that states the release before.
    declare(version("0.3.2"), **state)
  end

  def answer_pushes(*answers)
    # The branch's tip states the release before too.
    tip({ GEM => version("0.3.2") }, answers:)
  end

  def written = checkout.pushed.map { [it.message, it.files[GEM]] }

  def started = github.requests.grep(FakeGitHub::Started).map { [it.workflow, it.branch] }
end
