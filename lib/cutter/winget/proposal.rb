# frozen_string_literal: true

require_relative "asked"
require_relative "drafts"
require_relative "package"
require_relative "standing"
require_relative "unready"

module Cutter
  module WinGet
    class Proposal
      BODY = "[Cutter](https://github.com/setdef/Cutter) opened this request from the release that it published, " \
             "and `winget validate` passed the manifests."

      def initialize(identifier, community, fork, check)
        @identifier = identifier
        @package = Package.new(identifier, community.catalog)
        @requests = Requests.new(community, fork)
        @drafts = Drafts.new(identifier, @package, @requests, check)
      end

      def make(candidate)
        version = candidate.version
        standing = Standing.new(@identifier, @package, @requests)
        over = standing.over(version)
        over ? closed(over, version) : asked(candidate, standing.branch(version))
      end

      def show(candidate)
        version = candidate.version
        shown = "#{@identifier} #{version}"
        return "WinGet has #{shown}." if @package.versions.include?(version)

        "Cutter would propose #{shown} to Microsoft, with these manifests:\n\n#{@drafts.of(candidate)}"
      end

      private

      def closed(over, version)
        # Somebody else's request for the version may have been merged first.
        @requests.drop(@identifier.branch, version)
        "WinGet #{over} #{@identifier} #{version}."
      end

      def asked(candidate, branch)
        version = candidate.version
        request = @requests.waiting(branch, version) || put(candidate, branch)
        asks = request.asks
        raise Asked, asks.join("; ") if asks.any?

        "Microsoft reviews #{@identifier} #{version}: #{request}"
      end

      def put(candidate, branch)
        draft = @drafts.of(candidate)
        version = candidate.version
        @requests.put(branch, @identifier.placed(version, draft.manifests),
                      { title: draft.title("#{@identifier} version #{version}"), body: BODY })
      end
    end
  end
end
