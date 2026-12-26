# frozen_string_literal: true

require_relative "../github/raw_text"

module Cutter
  module CommandLine
    class TaggedTree
      # What `git ls-tree` writes before the path of a file: its mode, which a
      # symbolic link and a submodule have another of, its type, and its SHA.
      FILE = /\A100(?:644|755) blob \h+\t/

      def initialize(git, tag)
        @git = git
        # Whole, so that git takes no tag's name for an option or a branch.
        @tag = "refs/tags/#{tag}"
      end

      def paths
        listed = @git.run(["ls-tree", "-r", "-z", "--full-tree", @tag]).split("\0")
        listed.select(&:valid_encoding?).grep(FILE).map { it.sub(FILE, "") }
      end

      def text(path) = GitHub::RawText.new(@git.run(["cat-file", "blob", "#{@tag}:#{path}"])).to_s
    end
  end
end
