# frozen_string_literal: true

require_relative "package"
require_relative "standing"

module Cutter
  module WinGet
    class Proposal
      BODY = "[Cutter](https://github.com/setdef/Cutter) opened this request from the release that it published, " \
             "and `winget validate` passed the manifests."

      def initialize(identifier, community, fork, check)
        @identifier = identifier
        @package = Package.new(identifier, community)
        @requests = Requests.new(community, fork)
        @check = check
      end

      def make(candidate)
        version = candidate.version
        standing = Standing.new(main, @package, @requests)
        return "WinGet has #{@identifier} #{version}." if standing.published?(version)
        return "WinGet has or gets a newer version than #{@identifier} #{version}." if standing.superseded?(version)

        "Microsoft reviews #{@identifier} #{version}: #{asked(candidate, standing.branch(version))}"
      end

      private

      def main = "cutter/#{@identifier}"

      def asked(candidate, branch)
        open = @requests.find(branch)
        open && open.version == candidate.version ? open : put(candidate, branch)
      end

      def drafted(candidate)
        past = @requests.past(main) || @package.last
        past ? ["version", candidate.after(past)] : ["package", candidate.first(@identifier)]
      end

      def put(candidate, branch)
        kind, manifests = drafted(candidate)
        @check.pass(manifests)
        version = candidate.version
        @requests.put(branch, @identifier.placed(version, manifests),
                      { title: "New #{kind}: #{@identifier} version #{version}", body: BODY })
      end
    end
  end
end
