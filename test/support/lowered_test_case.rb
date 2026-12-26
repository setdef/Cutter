# frozen_string_literal: true

require "support/gone_change"
require "support/version_commit_test_case"

class LoweredTestCase < VersionCommitTestCase
  include GoneChange

  WRITES = "chore: write v0.5.0 into the version files"
  PAGES = "{paths: docs/*.md, before: 'tag: \"v', after: '\"'}"
  BOTH = "version-files: [{path: #{GEM}, kind: version.rb}, #{PAGES}]\n".freeze
  PLACES = "version-files: [#{PAGES}]\n".freeze

  private

  def page(*numbers) = numbers.map { %(gem "invoice", tag: "v#{it}"\n) }.join

  def past(files, settings: SETTINGS, messages: { WROTE => WRITES })
    # Runs with what each file states at each commit where that changed.
    trunk = FakePast.new(shas, files.to_h { |path, at| [path, texts(path, at)] }, messages)
    held(trunk: shas, files: HELD.fetch(:files).merge({ [".config/cutter.yml", SHA] => settings }, trunk.known))
    @checkout = FakeCheckout.new(trunk.files(SHA)).since(trunk)
    run_untagged
  end

  def texts(path, at)
    form = Hash.new(method(:page)).merge(GEM => method(:version))[path]
    at.transform_values { form.call(*it) }
  end

  def pushed = checkout.pushed.map(&:files)

  def assert_untouched(words)
    assert_equal [[], []], [checkout.pushed, github.published]
    assert_includes annotations, words
  end
end
