# frozen_string_literal: true

require "test_helper"
require "json"
require "cutter/github/new_commit"
require "support/client_test_case"

class GitHubNewCommitTest < ClientTestCase
  PARENT = "4f2a9c1#{'0' * 33}".freeze
  MESSAGE = "chore: write v0.4.0 into the version files"

  def initialize(name)
    super
    @sent = nil
  end

  def test_makes_a_tree_on_the_parents_and_a_commit_on_the_parent
    created = create("VERSION" => ["100755", "0.4.0\n".b])

    assert_equal "c" * 40, created
    assert_equal [tree("100755", content: "0.4.0\n"), { message: MESSAGE, tree: "a" * 40, parents: [PARENT] }], @sent
  end

  def test_sends_bytes_that_json_cant_hold_as_a_blob
    create("VERSION" => ["100644", [255, *"0.4.0\n".bytes].pack("C*")])

    assert_equal [{ content: "/zAuNC4wCg==", encoding: "base64" }, tree("100644", sha: "b" * 40)], @sent.take(2)
  end

  private

  def create(files)
    { "blobs" => "b", "trees" => "a", "commits" => "c" }.each do |path, letter|
      stand_in.on("POST #{REPO}/git/#{path}", { sha: letter * 40 }, 201)
    end
    Cutter::GitHub::NewCommit.new(connection, "repos/acme/invoice", PARENT).create(MESSAGE, files).tap { @sent = bodies }
  end

  def bodies = stand_in.requests.map { JSON.parse(it.body, symbolize_names: true) }

  def tree(mode, **held) = { base_tree: PARENT, tree: [{ path: "VERSION", mode:, type: "blob", **held }] }
end
