# frozen_string_literal: true

require_relative "draft"

module Cutter
  module WinGet
    class Drafts
      def initialize(identifier, package, requests, check)
        @identifier = identifier
        @package = package
        @requests = requests
        @check = check
      end

      def of(candidate)
        draft = Draft.of(@identifier, candidate, past)
        @check.pass(draft.manifests)
        draft
      end

      private

      def past
        # The words of a request that reviewers have read count before those of
        # the last version that WinGet has.
        [@requests.past(@identifier.branch), @package.last].compact.max_by(&:version)
      end
    end
  end
end
