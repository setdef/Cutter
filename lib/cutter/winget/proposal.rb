# frozen_string_literal: true

require_relative "community"
require_relative "fork"
require_relative "standing"

module Cutter
  module WinGet
    class Proposal
      BODY = "[Cutter](https://github.com/setdef/Cutter) opened this request from the release that it published, " \
             "and `winget validate` passed the manifests."

      def initialize(identifier, community, fork, check)
        @identifier = identifier
        @community = community
        @fork = fork
        @check = check
      end

      def make(candidate)
        version = candidate.version
        standing = Standing.new(@identifier, @community, @fork)
        return "WinGet has #{@identifier} #{version}." if standing.published?(version)
        return "WinGet has or gets a newer version than #{@identifier} #{version}." if standing.superseded?(version)

        "Microsoft reviews #{@identifier} #{version}: #{asked(candidate, standing)}"
      end

      private

      def asked(candidate, standing)
        version = candidate.version
        branch = standing.branch(version)
        open = standing.request(branch)
        return open if open && open.version == version

        past = standing.past
        put(branch, version, candidate.manifests(@identifier, past))
        words = { title: "New #{past ? 'version' : 'package'}: #{@identifier} version #{version}", body: BODY }
        open ? @community.amend(open, words) : @community.open(@fork.account, branch, words)
      end

      def put(branch, version, manifests)
        @check.pass(manifests)
        folder = "#{@identifier.folder}/#{version}"
        @fork.offer(branch, manifests.transform_keys { "#{folder}/#{it}" }, "#{@identifier} #{version}")
      end
    end
  end
end
