# frozen_string_literal: true

require "test_helper"
require "stringio"
require "tmpdir"
require "cutter/npm/program"
require "support/npm_script"

class NpmProgramTest < Minitest::Test
  Package = Data.define(:path) do
    def to_s = "@acme/invoice 0.4.0"
  end
  FAILED = { status: 1, out: '{"error":{"code":"E403","summary":"403 Forbidden\nmore"}}',
             err: "npm error 403\n" }.freeze

  def initialize(name)
    super
    @log = StringIO.new
    @asked = []
  end

  def test_publishes_the_file_with_the_tag_and_runs_no_script_of_the_package
    assert_nil publish
    assert_equal ["publish", "/a/invoice.tgz", "--tag", "latest", "--registry", "https://registry.npmjs.org", "--json",
                  "--ignore-scripts"], @asked[1..8]
  end

  def test_reads_no_settings_but_those_in_a_folder_of_its_own
    publish

    assert_equal(%w[user global cache],
                 %w[--userconfig --globalconfig --cache].map { File.basename(@asked.fetch(@asked.index(it) + 1)) })
  end

  def test_gives_npm_the_variables_it_is_told_to
    publish

    assert_equal "request-token", @asked.first
  end

  def test_gives_the_first_line_of_what_npm_says_is_wrong
    assert_equal "npm publish failed: 403 Forbidden", publish(**FAILED)
  end

  def test_gives_the_status_when_npm_says_nothing_it_can_read
    ["not json", "{}", '{"error":{}}'].each do |out|
      assert_equal "npm publish ended with 7", publish(status: 7, out:)
    end
  end

  def test_shows_what_npm_writes_in_the_log
    publish(**FAILED)

    assert_equal "Cutter: npm publish @acme/invoice 0.4.0 --tag latest, to https://registry.npmjs.org\nnpm error 403\n",
                 @log.string
  end

  private

  def publish(**)
    Dir.mktmpdir do |folder|
      script = NpmScript.new(folder, **)
      variables = { "PATH" => script.search_path, "ACTIONS_ID_TOKEN_REQUEST_TOKEN" => "request-token" }
      Cutter::Npm::Program.new("https://registry.npmjs.org", variables, @log).publish(Package.new("/a/invoice.tgz"),
                                                                                      "latest")
                          .tap do
        @asked = script.asked
      end
    end
  end
end
