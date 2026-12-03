# frozen_string_literal: true

require_relative "error"

module Cutter
  module GitHub
    class BisectBranches
      HEADS = "refs/heads/"
      PREFIX = "bisect/"
      NAME = %r{\Abisect/[0-9a-f]{40}\z}

      def initialize(connection, repository)
        @connection = connection
        @path = "#{repository}/git"
      end

      def names
        refs = @connection.request("GET", "#{@path}/matching-refs/heads/#{PREFIX}?per_page=100")
        refs.pages(@connection).flatten.map { it.fetch("ref").delete_prefix(HEADS) }.grep(NAME)
      end

      def create(branch, commit)
        ref = ref(branch)
        raise Error, "#{commit.inspect} isn't the SHA in #{branch}" unless branch.delete_prefix(PREFIX) == commit

        # GitHub refuses a reference at a commit whose workflow files differ
        # from the default branch's, and a token that may not write contents,
        # the same way each time.
        @connection.request("POST", "#{@path}/refs", body: { ref:, sha: commit }).rejecting.check
      end

      def delete(branch) = @connection.request("DELETE", "#{@path}/#{ref(branch)}").check

      private

      def ref(branch)
        raise Error, "#{branch.inspect} isn't #{PREFIX} and a full SHA" unless NAME.match?(branch)

        "#{HEADS}#{branch}"
      end
    end
  end
end
