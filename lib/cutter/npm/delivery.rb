# frozen_string_literal: true

require_relative "standing"

module Cutter
  module Npm
    class Delivery
      def initialize(registry, program, step, lookout)
        @registry = registry
        @program = program
        @step = step
        @lookout = lookout
      end

      def publish(package, version)
        standing = Standing.new(package, @registry)
        problem = @program.publish(package, standing.dist_tag(version))
        # npm may have taken a package whose answer never came.
        return problem if problem && !standing.taken?

        @step.summarize("Published #{package} to npm.")
        nil
      end

      def await(packages) = @lookout.await(packages)

      def pass(packages)
        packages.each { @step.notice("npm has #{it} already, so Cutter published nothing of it") }
      end
    end
  end
end
